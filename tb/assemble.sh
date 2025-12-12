#!/bin/bash
#
#  Usage:
#      ./assemble.sh <file.s> [output.hex]
#
#
#  A copy is always written to:
#      tb/test_out/<program-name>/program.hex
#

set -e  # Stop on any error

# ===== Check args =====
if [[ $# -lt 1 ]]; then
    echo "Usage: ./assemble.sh <file.s> [output.hex]"
    exit 1
fi

INPUT="$1"
BASE=$(basename "$INPUT" .s)
SCRIPT_DIR=$(dirname "$(realpath "$0")")

if [[ -n "$2" ]]; then
    OUT_HEX="$2"
else
    OUT_HEX="$SCRIPT_DIR/../program.hex"
fi

# Delete 
rm -rf test_out
# Always create a test_out folder for disassembly + logs
LOG_DIR="$SCRIPT_DIR/test_out/$BASE"
mkdir -p "$LOG_DIR"

echo "=== ASSEMBLING $INPUT ==="
echo "Output HEX will be: $OUT_HEX"

riscv64-unknown-elf-as -march=rv32im -mabi=ilp32 -o a.out "$INPUT"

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
