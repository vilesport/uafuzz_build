#!/bin/bash
PUT="example"
runmode=$1
timeout=$2
targets=$3

/usr/local/bin/graph-easy --input=callgraph.gdl --output=callgraph.dot 2> /dev/null ;
cp callgraph.dot callgraph.gdl example.ida example.ida_orig $UAFBENCH_PATH/ida/example/ ;

# Checkout source code
cd $PUT; export SUBJECT=$PWD;

# # Compile source code
# rm example example-asan
# gcc -g -m32 example.c -o example
# gcc -g -m32 -fsanitize=address example.c -o example-asan

# Prepare working directories
cd $SUBJECT; rm -rf obj-$runmode; mkdir obj-$runmode; export FUZZ_DIR=$SUBJECT/obj-$runmode; cd $FUZZ_DIR ;
mkdir in; echo "" > in/in

# Fuzzing
cp $SUBJECT/example $PUT; cp $targets .
$UAFUZZ_PATH/scripts/preprocess.py --no_ida -f $PUT -v $targets -o $FUZZ_DIR
$UAFUZZ_PATH/scripts/run_uafuzz.py --no_ida -f $FUZZ_DIR/$PUT -M fuzz -i $FUZZ_DIR/in -o run -r "$FUZZ_DIR/$PUT @@" -I $runmode -T "$FUZZ_DIR/$PUT.tgt" -to $timeout
