#!/bin/bash

# ===============================================================
#  assemble.sh — Assemble a RISC-V .s program into LITTLE-ENDIAN
#  32-bit hex words for instr_mem.sv
#
#  WORKS ON: macOS, Linux, Homebrew toolchains
# ===============================================================

set -e  # stop on any error

if [[ $# -eq 0 ]]; then
    echo "Usage: ./assemble.sh <file.s>"
    exit 1
fi

INPUT=$1
BASE=$(basename "$INPUT" .s)
SCRIPT_DIR=$(dirname "$(realpath "$0")")

OUT_HEX="$SCRIPT_DIR/../program.hex"
LOG_DIR="$SCRIPT_DIR/test_out/$BASE"

mkdir -p "$LOG_DIR"

echo "=== ASSEMBLING $INPUT ==="

# ---------------------------------------------------------------
# 1. Assemble → a.out
# ---------------------------------------------------------------
riscv64-unknown-elf-as -march=rv32im -mabi=ilp32 -o a.out "$INPUT"

# ---------------------------------------------------------------
# 2. Link → a.out.reloc (starting at address 0)
# ---------------------------------------------------------------
riscv64-unknown-elf-ld -m elf32lriscv \
    -Ttext=0x00000000 \
    -o a.out.reloc a.out

# ---------------------------------------------------------------
# 3. Extract .text section → raw machine code bytes
# ---------------------------------------------------------------
riscv64-unknown-elf-objcopy -O binary -j .text a.out.reloc a.bin

# ---------------------------------------------------------------
# 4. Also generate human-readable disassembly
# ---------------------------------------------------------------
riscv64-unknown-elf-objdump -d -M numeric a.out.reloc \
    > "$LOG_DIR/program.dis"

# ---------------------------------------------------------------
# 5. Convert raw bytes → 32-bit LITTLE-ENDIAN HEX WORDS
#    This is the ONLY format instr_mem.sv accepts.
# ---------------------------------------------------------------

if command -v xxd >/dev/null 2>&1; then
    # macOS + most Linux systems
    echo "Using xxd for hex generation"
    xxd -p -c 4 a.bin \
        | sed 's/\(..\)\(..\)\(..\)\(..\)/\4\3\2\1/' \
        > "$OUT_HEX"
else
    # fallback for old systems
    echo "Using od for hex generation"
    od -v -An -t x1 a.bin \
        | tr -d '\n ' \
        | sed 's/.\{8\}/&\n/g' \
        | sed 's/\(..\)\(..\)\(..\)\(..\)/\4\3\2\1/' \
        > "$OUT_HEX"
fi

# ---------------------------------------------------------------
# 6. Copy into test_out so verify.cpp can save it
# ---------------------------------------------------------------
cp "$OUT_HEX" "$LOG_DIR/program.hex"

# ---------------------------------------------------------------
# 7. Cleanup
# ---------------------------------------------------------------
rm -f a.out a.out.reloc a.bin

echo "=== DONE ==="
echo "Wrote HEX to: $OUT_HEX"
echo "Instruction count: $(wc -l < "$OUT_HEX")"
echo "First 5 instructions:"
head -5 "$OUT_HEX"
