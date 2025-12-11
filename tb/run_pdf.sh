#!/bin/bash
set -e

echo "=== Assembling PDF Program ==="

# Correct path: asm folder is INSIDE tb

#to accept 1 argument in the request, must use datafile
DATAFILE="$1" 

#if user enters null input after the bash execute
if [[ -z "$DATAFILE" ]]; then
    echo "Usage: ./run_pdf.sh <gaussian|triangle|sine|noisy>"
    exit 1
fi

# Append .mem if the user didn't include it
if [[ "$DATAFILE" != *.mem ]]; then
    DATAFILE="${DATAFILE}.mem"
fi

# Check file exists
if [[ ! -f "tests/reference/$DATAFILE" ]]; then
    echo "ERROR: tests/reference/$DATAFILE not found!"
    exit 1
fi

echo "=== Running PDF using data file: $DATAFILE ==="

./assemble.sh asm/5_pdf.s

echo "Copying output..."
cp ../program.hex program.hex
cp "tests/reference/$DATAFILE" data.hex
echo "Copied tests/reference/$DATAFILE → data.hex"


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