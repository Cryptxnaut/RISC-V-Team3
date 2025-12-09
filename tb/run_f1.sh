#!/bin/bash
set -e

echo "=== Assembling F1 program ==="

# Correct path: asm folder is INSIDE tb
./assemble.sh asm/F1Assembly.s

echo "Copying output..."
cp ../program.hex program.hex
echo "Generated f1.mem"


echo "=== Building Verilator model with VBuddy ==="

# Collect all RTL files recursively
RTL_FILES=$(find ../rtl -type f -name "*.sv")

verilator -Wall --trace --cc --exe \
    -Wno-WIDTHEXPAND \
    -Wno-WIDTHTRUNC \
    -Wno-UNOPTFLAT \
    -Wno-UNUSEDSIGNAL \
    -Wno-UNDRIVEN \
    -Wno-SYNCASYNCNET \
    -Wno-CASEINCOMPLETE \
    -Wno-UNUSEDPARAM \
    ./f1_vbuddy.cpp  \
    $RTL_FILES \
    --top-module top




make -C obj_dir -f Vtop.mk -j

echo "=== Running F1 Lights on VBuddy ==="
./obj_dir/Vtop
