#!/bin/bash
PUT="example"
runmode=$1
timeout=$2
targets=$3

/usr/local/bin/graph-easy --input=callgraph.gdl --output=callgraph.dot 2> /dev/null ;
cp callgraph.dot callgraph.gdl example.ida example.ida_orig $UAFBENCH_PATH/ida/example/ ;

# Checkout source code
cd $PUT; export SUBJECT=$PWD;

# Prepare working directories
cd $SUBJECT; rm -rf obj-$runmode; mkdir obj-$runmode; export FUZZ_DIR=$SUBJECT/obj-$runmode; cd $FUZZ_DIR ;
mkdir in; echo "" > in/in

cp $SUBJECT/example $PUT ;
timeout -sHUP ${timeout}m $SCRIPTS/run_afl.py -f $FUZZ_DIR/$PUT  -Q -i $FUZZ_DIR/in -o run -r "$FUZZ_DIR/$PUT @@" -to $timeout