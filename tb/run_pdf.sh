#!/bin/bash
set -e

echo "=== Assembling PDF Program ==="

# Correct path: asm folder is INSIDE tb
./assemble.sh asm/PDFAssembly.s

echo "Copying output..."
cp ../program.hex program.hex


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
    ./pdf_vbuddy.cpp  \
    $RTL_FILES \
    --top-module top




make -C obj_dir -f Vtop.mk -j

echo "=== Running PDF on VBuddy ==="
./obj_dir/Vtop