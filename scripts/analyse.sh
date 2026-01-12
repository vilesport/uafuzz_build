#!/bin/sh
~/tools/ida_pro/idat -B "-S./ida9.py -o=$PWD -cg=True -i=True" $1 ;
cp $PWD/example.ida $PWD/example.ida_orig ;
~/tools/ida_pro/idat -B "-S./ida9.py -o=$PWD -cg=True" $1 ;
