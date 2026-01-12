#!/usr/bin/env python3

import os
import argparse

def main(bin_file, out_dir):
    out_dir = os.path.abspath(out_dir)
    if not os.path.exists(out_dir):
        os.makedirs(out_dir)
    filename = os.path.basename(bin_file)
    cmd = f"~/tools/ida_pro/idat -B \"-S./ida9.py -o={out_dir} -cg=True -i=True\" {bin_file}"
    os.system(cmd)
    
    cmd = f"cp {out_dir}/{filename}.ida {out_dir}/{filename}.ida_orig ;"
    os.system(cmd)
    cmd = f"~/tools/ida_pro/idat -B \"-S./ida9.py -o={out_dir} -cg=True\" {bin_file} ;"
    os.system(cmd)
    
# Parse the input arguments
if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('-i', '--bin_file', type=str, required=True,
                            help="Full path of binary file")
    parser.add_argument('-o', '--out_dir', type=str, required=False,
                            help="Full path of UAFuzz output directory")

    args = parser.parse_args()

    bin_file = args.bin_file
    out_dir = args.out_dir
    
    main(bin_file, out_dir)