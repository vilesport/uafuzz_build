# UAFuzz Experimental Environment

- This repository provides a reproducible environment for building, running, and evaluating UAFuzz, a binary-level directed greybox fuzzer for Use-After-Free (UAF) vulnerabilities, as described in the paper:
  - Binary-level Directed Fuzzing for Use-After-Free Vulnerabilities - Nguyen et al., RAID 2020
- The setup is designed for academic experimentation and benchmarking, especially for comparing UAFuzz with AFL-QEMU on real-world CVEs.

## Repository Structure

```
.
├── afl-2.52b/            # AFL 2.52b source (for AFL)
├── scripts/              # Helper scripts (run_uafuzz.py, run_afl.py, etc.)
├── targets/              # Target example files 
├── uafbench/             # Benchmark programs and CVE test cases
├── uafuzz/               # UAFuzz source code (Binsec-based)
├── Dockerfile            # Docker build file for the environment
├── docker-compose.yml    # Docker compose for running experiments
├── start.sh              # Docker start.sh
├── Graph-Easy-0.76.tar.gz# Graph-Easy (for call graph conversion)
├── Python-2.7.18.tgz     # Python 2.7 (required by UAFuzz scripts)
├── afl-2.52b.tgz         # AFL archive
├── v2.10.0.tar.gz        # QEMU 2.10.0 source (used for patch AFL-QEMU mode of AFL)
```

## Purpose of This Repository

- This repository is not a general-purpose fuzzer distribution.
- It is intended to:
  - Build and run UAFuzz in a controlled Docker environment
  - Reproduce and analyze Use-After-Free vulnerabilities
  - Compare UAFuzz vs AFL-QEMU in terms of:
    - Fuzzing focus
    - Directed path exploration
    - Coverage behavior near UAF bug traces
- Support final project reports
