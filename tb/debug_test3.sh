#!/bin/bash
#Debug script for test 3 - generates waveform for analysis

cd "$(dirname "$0")"

echo "========================================"
echo "Debugging Test 3: 3_lbu_sb.s"
echo "========================================"

# Assemble test 3
echo "Assembling test..."
bash assemble.sh "asm/3_lbu_sb.s" "../rtl/control_unit/program.mem" > /dev/null 2>&1

if [ $? -ne 0 ]; then
    echo "ERROR: Failed to assemble test"
    exit 1
fi

# Clear register file
python3 -c "for i in range(32): print('00000000')" > ../rtl/alu/reg_file.mem

# Clean and rebuild
echo "Rebuilding simulation..."
rm -rf obj_dir
./doit.sh verify.cpp > /dev/null 2>&1

if [ $? -ne 0 ]; then
    echo "ERROR: Build failed"
    exit 1
fi

# Run with waveform generation
echo "Running test with waveform generation..."
export EXPECTED_A0=300
./obj_dir/Vdut > test3_output.txt 2>&1

# Check if waveform was generated
if [ -f "waveform.vcd" ]; then
    echo ""
    echo "✓ Waveform generated: tb/waveform.vcd"
    echo ""
    echo "To view the waveform, use GTKWave:"
    echo "  gtkwave tb/waveform.vcd"
    echo ""
    echo "Key signals to examine:"
    echo "  - TOP.top_top_inst.MEMORY.data_cache_inst.current_state"
    echo "  - TOP.top_top_inst.MEMORY.data_cache_inst.req_addr"
    echo "  - TOP.top_top_inst.MEMORY.data_cache_inst.req_wdata"
    echo "  - TOP.top_top_inst.MEMORY.data_cache_inst.req_byte_en"
    echo "  - TOP.top_top_inst.MEMORY.data_cache_inst.cache_data[0][0]"
    echo "  - TOP.top_top_inst.MEMORY.data_cache_inst.cache_data[0][1]"
    echo "  - TOP.top_top_inst.MEMORY.data_cache_inst.hit_any"
    echo "  - TOP.top_top_inst.MEMORY.ALUResultM_M"
    echo "  - TOP.top_top_inst.MEMORY.WriteDataM_aligned"
    echo "  - TOP.top_top_inst.MEMORY.ByteEnM_shifted"
    echo ""
else
    echo "ERROR: Waveform file not generated"
fi

echo "Test output:"
cat test3_output.txt

rm -f test3_output.txt
