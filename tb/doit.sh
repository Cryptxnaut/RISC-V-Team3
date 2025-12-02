#!/bin/bash

# =============================================================================
# Script to run Verilator testbenches with GoogleTest
# Usage: ./doit.sh [<test_file1.cpp> <test_file2.cpp> ...]
# If no test files are given, runs all .cpp files in the tests folder.
# =============================================================================

# Constants
SCRIPT_DIR=$(dirname "$(realpath "$0")")
TEST_FOLDER=$(realpath "$SCRIPT_DIR/tests")
RTL_FOLDER=$(realpath "$SCRIPT_DIR/../rtl")
GREEN=$(tput setaf 2)
RED=$(tput setaf 1)
RESET=$(tput sgr0)

# Counters
passes=0
fails=0

# Determine test files to run
if [[ $# -eq 0 ]]; then
    files=(${TEST_FOLDER}/*.cpp)
else
    files=("$@")
fi

# Cleanup
rm -rf obj_dir

cd "$SCRIPT_DIR" || exit 1

# Find GoogleTest installation
GTEST_BASE=$(brew --prefix googletest 2>/dev/null)
if [ -z "$GTEST_BASE" ]; then
    echo "${RED}Error: GoogleTest not found via Homebrew.${RESET}"
    exit 1
fi
GTEST_INCLUDE="$GTEST_BASE/include"
GTEST_LIB="$GTEST_BASE/lib"

# Iterate through each test file
for file in "${files[@]}"; do
    test_name=$(basename "$file" _tb.cpp | cut -f1 -d-)

    # Handle "verify.cpp" special case
    if [ "$test_name" == "verify.cpp" ]; then
        test_name="top"
    fi

    # Search RTL recursively for matching .sv file
    RTL_FILE=$(find "$RTL_FOLDER" -type f -name "${test_name}.sv" | head -n 1)

    if [ -z "$RTL_FILE" ]; then
        echo "${RED}Error: Could not find ${test_name}.sv in RTL folder or subfolders.${RESET}"
        ((fails++))
        continue
    fi

    echo "==== Running test: $file ===="
    echo "Using RTL file: $RTL_FILE"

    # Run Verilator
    verilator -Wall --trace \
              -cc "$RTL_FILE" \
              --exe "$file" \
              -y "$RTL_FOLDER" \
              --prefix "Vdut" \
              -o Vdut \
              -CFLAGS "-std=c++17 -isystem ${GTEST_INCLUDE}" \
              -LDFLAGS "-L${GTEST_LIB} -lgtest -lgtest_main -lpthread"

    # Build
    make -j -C obj_dir -f Vdut.mk || { echo "${RED}Build failed for $file${RESET}"; ((fails++)); continue; }

    # Run simulation
    ./obj_dir/Vdut
    if [ $? -eq 0 ]; then
        echo "${GREEN}PASS: $file${RESET}"
        ((passes++))
    else
        echo "${RED}FAIL: $file${RESET}"
        ((fails++))
    fi
done

# Summary
total=$((passes + fails))
if [ $fails -eq 0 ]; then
    echo "${GREEN}Success! All ${passes}/${total} test(s) passed!${RESET}"
    exit 0
else
    echo "${RED}Failure! Only ${passes}/${total} test(s) passed.${RESET}"
    exit 1
fi
