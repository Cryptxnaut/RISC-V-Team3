#!/bin/bash


set -e  # Stop on any error

# Delete 
rm -rf test_out
# Always create a test_out folder for disassembly + logs
LOG_DIR="$SCRIPT_DIR/test_out/$BASE"
mkdir -p "$LOG_DIR"

echo "=== ASSEMBLING $INPUT ==="
echo "Output HEX will be: $OUT_HEX"

# ----------------------------------------------------------------------
# 1. Assemble → a.out
# ----------------------------------------------------------------------
riscv64-unknown-elf-as -march=rv32im -mabi=ilp32 -o a.out "$INPUT"

# ----------------------------------------------------------------------
# 2. Link at address 0x00000000
# ----------------------------------------------------------------------
riscv64-unknown-elf-ld -m elf32lriscv \
    -Ttext=0x00000000 \
    -o a.out.reloc a.out


riscv64-unknown-elf-objcopy -O binary -j .text a.out.reloc a.bin

riscv64-unknown-elf-objdump -d -M numeric a.out.reloc \
    > "$LOG_DIR/program.dis"


echo "Generating hex..."

if command -v xxd >/dev/null; then
    xxd -p -c 4 a.bin \
        | sed 's/\(..\)\(..\)\(..\)\(..\)/\4\3\2\1/' \
        > "$OUT_HEX"
else
    od -v -An -t x1 a.bin \
        | tr -d '\n ' \
        | sed 's/.\{8\}/&\n/g' \
        | sed 's/\(..\)\(..\)\(..\)\(..\)/\4\3\2\1/' \
        > "$OUT_HEX"
fi


cp "$OUT_HEX" "$LOG_DIR/program.hex"



rm -f a.out a.out.reloc a.bin

echo "=== DONE ==="
echo "Wrote HEX file to: $OUT_HEX"
echo "Also copied to:   $LOG_DIR/program.hex"
echo "Instruction count: $(wc -l < "$OUT_HEX")"
echo "First 5 instructions:"
head -5 "$OUT_HEX"