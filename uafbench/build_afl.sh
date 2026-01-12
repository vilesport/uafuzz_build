#!/bin/sh
cd ./afl-2.52b ;
make clean all ;
cd qemu_mode ;
export CPU_TARGET="i386" ;
./build_qemu_support.sh