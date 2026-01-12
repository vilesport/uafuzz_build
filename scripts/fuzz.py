#!/usr/bin/env python2

import os
import sys
import argparse
import shutil

def die(msg):
    print("[-] ERROR:", msg)
    sys.exit(1)

def run(cmd):
    # print("[+] CMD:", cmd)
    os.system(cmd)

def mode_valgrind(bin_path, out_dir):
    """
    Run the binary once under Valgrind to produce a .valgrind report
    """
    out_dir = os.path.abspath(out_dir)
    bin_path = os.path.abspath(bin_path)
    if not os.path.exists(out_dir):
        os.makedirs(out_dir)

    bin_name = os.path.basename(bin_path)
    report = os.path.join(out_dir, bin_name + ".valgrind")

    cmd = (
        "valgrind "
        "--tool=memcheck "
        "--track-origins=yes "
        "--leak-check=no "
        "--errors-for-leak-kinds=none "
        "--log-file=%s "
        "%s %s.input"
        % (report, bin_path, bin_path)
    )
    print("[*] Running Valgrind cmd " + cmd)
    run(cmd)
    print("[+] Valgrind report written to:", report)


def mode_fuzz(input_dir, out_dir, timeout):
    """
    Use uafuzz to fuzz the binary using a pre-generated .valgrind report
    """
    input_dir = os.path.abspath(input_dir)
    out_dir   = os.path.abspath(out_dir)

    bin_name = os.path.basename(input_dir)
    bin_path = os.path.join(input_dir, bin_name)
    valgrind_report = os.path.join(input_dir, bin_name + ".valgrind")

    if not os.path.isfile(valgrind_report):
        die("missing valgrind report: %s" % valgrind_report)

    UAFUZZ_PATH   = os.environ.get("UAFUZZ_PATH")
    UAFBENCH_PATH = os.environ.get("UAFBENCH_PATH")

    if not UAFUZZ_PATH or not UAFBENCH_PATH:
        die("UAFUZZ_PATH and UAFBENCH_PATH must be set")

    # ------------------------------------------
    # 1. Prepare IDA cache (no_ida workflow)
    # ------------------------------------------
    ida_dst = os.path.join(UAFBENCH_PATH, "ida", bin_name)
    if not os.path.exists(ida_dst):
        os.makedirs(ida_dst)

    run("/usr/local/bin/graph-easy --input=%s/callgraph.gdl --output=%s/callgraph.dot" % (input_dir, input_dir))

    for f in ["callgraph.dot", "callgraph.gdl", bin_name + ".ida", bin_name + ".ida_orig", bin_name + ".funcs"]:
        src = os.path.join(input_dir, f)
        if not os.path.exists(src):
            die("missing required file: %s" % f)
        shutil.copy(src, ida_dst)

    # ------------------------------------------
    # 2. Prepare fuzz directory
    # ------------------------------------------
    objdir = os.path.join(out_dir, "obj-uafuzz")
    if os.path.exists(objdir):
        shutil.rmtree(objdir)
    os.makedirs(objdir)

    os.chdir(objdir)

    os.makedirs("in")
    run("echo \"\" > in/in")

    shutil.copy(bin_path, bin_name)
    shutil.copy(valgrind_report, ".")

    # ------------------------------------------
    # 3. Preprocess (consume .valgrind REPORT)
    # ------------------------------------------
    run(
        "%s/scripts/preprocess.py "
        "--no_ida "
        "-f %s "
        "-v %s "
        "-o %s"
        % (
            UAFUZZ_PATH,
            bin_path,
            bin_path + ".valgrind",
            objdir,
        )
    )

    # ------------------------------------------
    # 4. Run uafuzz
    # ------------------------------------------
    run(
        "%s/scripts/run_uafuzz.py "
        "--no_ida "
        "-f %s "
        "-M fuzz "
        "-i %s "
        "-o run "
        "-r \"%s @@\" "
        "-I uafuzz "
        "-T %s.tgt "
        "-to %s"
        % (
            UAFUZZ_PATH,
            os.path.join(objdir, bin_name),
            os.path.join(objdir, "in"),
            os.path.join(objdir, bin_name),
            os.path.join(objdir, bin_name),
            timeout,
        )
    )


# =====================================================
# CLI
# =====================================================
if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("mode", choices=["valgrind", "fuzz"])
    parser.add_argument("-i", "--input_dir", required=True,
                        help="Input directory (example/)")
    parser.add_argument("-o", "--out_dir", required=True,
                        help="Output directory")
    parser.add_argument("-t", "--timeout", default="60",
                        help="Per-input timeout (ms)")

    args = parser.parse_args()

    bin_name = os.path.basename(os.path.abspath(args.input_dir))
    bin_path = os.path.join(args.input_dir, bin_name)

    if args.mode == "valgrind":
        mode_valgrind(args.input_dir, args.out_dir)
    else:
        mode_fuzz(args.input_dir, args.out_dir, args.timeout)
