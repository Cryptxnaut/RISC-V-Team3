#!/bin/bash
# Script to run all 5 CPU tests by assembling each program and running verify.cpp

SCRIPT_DIR=$(dirname "$(realpath "$0")")
cd "$SCRIPT_DIR"

GREEN=$(tput setaf 2)
RED=$(tput setaf 1)
YELLOW=$(tput setaf 3)
RESET=$(tput sgr0)

# Test configurations: program_name expected_a0_value
declare -a TESTS=(
    "1_addi_bne:254"
    "2_li_add:1000"
    "3_lbu_sb:300"
    "4_jal_ret:53"
    "5_pdf:15363"
)

passes=0
fails=0

echo "${YELLOW}======================================${RESET}"
echo "${YELLOW}Running All 5 CPU Integration Tests${RESET}"
echo "${YELLOW}======================================${RESET}"
echo ""

for test_config in "${TESTS[@]}"; do
    IFS=':' read -r test_name expected_value <<< "$test_config"
    
    echo "${YELLOW}==== Test: ${test_name} (Expected a0=${expected_value}) ====${RESET}"
    
    # Assemble the program
    echo "Assembling asm/${test_name}.s..."
    bash assemble.sh "asm/${test_name}.s" "../rtl/control_unit/program.mem" > /dev/null 2>&1
    
    if [ $? -ne 0 ]; then
        echo "${RED}Failed to assemble ${test_name}.s${RESET}"
        ((fails++))
        continue
    fi
    
    # Clear register file to zeros
    python3 -c "for i in range(32): print('00000000')" > ../rtl/alu/reg_file.mem
    
    # Clean and rebuild
    rm -rf obj_dir
    
    # Run the test with expected value as environment variable
    export EXPECTED_A0="${expected_value}"
    ./doit.sh verify.cpp > /dev/null 2>&1
    result=$?
    
    if [ $result -eq 0 ]; then
        echo "${GREEN}✓ PASS: ${test_name}${RESET}"
        ((passes++))
    else
        echo "${RED}✗ FAIL: ${test_name}${RESET}"
        ((fails++))
    fi
    echo ""
done

echo "${YELLOW}======================================${RESET}"
total=$((passes + fails))
if [ $fails -eq 0 ]; then
    echo "${GREEN}SUCCESS! All ${passes}/${total} tests passed!${RESET}"
    exit 0
else
    echo "${RED}FAILURE! Only ${passes}/${total} tests passed.${RESET}"
    exit 1
fi
