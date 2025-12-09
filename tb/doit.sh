#!/bin/bash

# =============================================================================
# Script to run Verilator testbenches with GoogleTest
# =============================================================================

SCRIPT_DIR=$(dirname "$(realpath "$0")")
TEST_FOLDER=$(realpath "$SCRIPT_DIR/tests")
# RTL_FOLDER=$(realpath "$SCRIPT_DIR/../rtl/pipeline_tops")
RTL_FOLDER=$(realpath "$SCRIPT_DIR/../rtl/cache")

GREEN=$(tput setaf 2)
RED=$(tput setaf 1)
RESET=$(tput sgr0)

passes=0
fails=0

# Determine test files to run
if [[ $# -eq 0 ]]; then
    # No arguments → run every test in tests/
    files=("$TEST_FOLDER"/*.cpp)
else
    # One argument → run only that test
    arg="$1"

    # If user passed full path
    if [[ -f "$arg" ]]; then
        files=("$arg")
    # If user passed only a filename (e.g. top_tb.cpp)
    elif [[ -f "$TEST_FOLDER/$arg" ]]; then
        files=("$TEST_FOLDER/$arg")
    else
        echo "${RED}Error: Testbench '$arg' not found.${RESET}"
        exit 1
    fi
fi


# Cleanup
rm -rf obj_dir

cd "$SCRIPT_DIR" || exit 1

# Find GoogleTest
GTEST_BASE=$(brew --prefix googletest 2>/dev/null)
if [ -z "$GTEST_BASE" ]; then
    echo "${RED}Error: GoogleTest not found via Homebrew.${RESET}"
    exit 1
fi
GTEST_INCLUDE="$GTEST_BASE/include"
GTEST_LIB="$GTEST_BASE/lib"

# Test loop
for file in "${files[@]}"; do
    test_name=$(basename "$file" _tb.cpp | cut -f1 -d-)

    # Special handling for verify.cpp - use pipelined top_top
    if [ "$test_name" == "verify.cpp" ]; then
        test_name="top_top"
        # Exclude the old single-cycle top.sv to avoid conflicts
        RTL_SOURCES=($(find "$RTL_FOLDER" -type f -name "*.sv" ! -name "top.sv"))
    else
        RTL_SOURCES=($(find "$RTL_FOLDER" -type f -name "*.sv"))
    fi

    echo "==== Running test: $file ===="

    # Additional Verilator flags for verify.cpp
    EXTRA_VFLAGS=""
    Y_FLAG="-y \"$RTL_FOLDER\""
    if [ "$test_name" == "top_top" ]; then
        EXTRA_VFLAGS="-Wno-fatal"
        Y_FLAG=""  # Don't use -y to avoid finding excluded top.sv
    fi

    # Run Verilator
    verilator -Wall $EXTRA_VFLAGS --trace \
        -cc "${RTL_SOURCES[@]}" \
        --exe "$file" \
        --top-module "$test_name" \
        $Y_FLAG \
        --prefix "Vdut" \
        -CFLAGS "-std=c++17 -isystem ${GTEST_INCLUDE}" \
        -LDFLAGS "-L${GTEST_LIB} -lgtest -lgtest_main -lpthread" \
        -o Vdut

    # Build
    make -j -C obj_dir -f Vdut.mk || {
        echo "${RED}Build failed for $file${RESET}"
        ((fails++))
        continue
    }

    # Run
    ./obj_dir/Vdut
    if [ $? -eq 0 ]; then
        echo "${GREEN}PASS: $file${RESET}"
        ((passes++))
    else
        echo "${RED}FAIL: $file${RESET}"
        ((fails++))
    fi

done

total=$((passes + fails))
if [ $fails -eq 0 ]; then
    echo "${GREEN}Success! All ${passes}/${total} test(s) passed!${RESET}"
    exit 0
else
    echo "${RED}Failure! Only ${passes}/${total} test(s) passed.${RESET}"
    exit 1
fi