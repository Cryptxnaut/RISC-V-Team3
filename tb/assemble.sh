#!/bin/bash
# ======================================================================
#  assemble.sh — Assemble a RISC-V RV32I .s file into a LITTLE-ENDIAN
#  instruction memory hex file suitable for instr_mem.sv
#
#  Usage:
#      ./assemble.sh <file.s> [output.hex]
#
#  If output.hex is omitted, the default will be:
#      tb/../program.hex     (same behavior as before)
#
#  A copy is always written to:
#      tb/test_out/<program-name>/program.hex
#
# ======================================================================

set -e  # Stop on any error

# ===== Check args =====
if [[ $# -lt 1 ]]; then
    echo "Usage: ./assemble.sh <file.s> [output.hex]"
    exit 1
fi

INPUT="$1"
BASE=$(basename "$INPUT" .s)
SCRIPT_DIR=$(dirname "$(realpath "$0")")

# If user provides OUTPUT, use it.
# Otherwise default to the old behavior (project/program.hex)
if [[ -n "$2" ]]; then
    OUT_HEX="$2"
else
    OUT_HEX="$SCRIPT_DIR/../program.hex"
fi

# Delete please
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

# ----------------------------------------------------------------------
# 3. Extract .text into raw machine code bytes
# ----------------------------------------------------------------------
riscv64-unknown-elf-objcopy -O binary -j .text a.out.reloc a.bin

# ----------------------------------------------------------------------
# 4. Human-readable disassembly → program.dis
# ----------------------------------------------------------------------
riscv64-unknown-elf-objdump -d -M numeric a.out.reloc \
    > "$LOG_DIR/program.dis"

# ----------------------------------------------------------------------
# 5. Convert bytes → 32-bit LITTLE-ENDIAN instruction words
# ----------------------------------------------------------------------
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

# ----------------------------------------------------------------------
# 6. Save a copy inside test_out (for test infrastructure)
# ----------------------------------------------------------------------
cp "$OUT_HEX" "$LOG_DIR/program.hex"

# ----------------------------------------------------------------------
# 7. Cleanup temp files
# ----------------------------------------------------------------------
rm -f a.out a.out.reloc a.bin

# ----------------------------------------------------------------------
# 8. Summary
# ----------------------------------------------------------------------
echo "=== DONE ==="
echo "Wrote HEX file to: $OUT_HEX"
echo "Also copied to:   $LOG_DIR/program.hex"
echo "Instruction count: $(wc -l < "$OUT_HEX")"
echo "First 5 instructions:"
head -5 "$OUT_HEX"
