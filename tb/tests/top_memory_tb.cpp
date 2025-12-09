#include "top_memory_testbench.h"

unsigned int ticks = 0;

/*
All tests included:

--- ORIGINAL TESTS ---
1. Single write/read sanity check
2. Pipeline register passthrough
3. Reset clears W-stage

--- NEW ESSENTIAL TESTS ---
4. Basic memory write + read
5. Multiple writes to different addresses
6. M_W passthrough and reset
7. Address alignment + boundary
8. Read-before-write default
9. ResultSrc passthrough
*/

TEST_F(TopMemoryTestbench, Original_BasicSingleWriteRead) {
    test_basic_write_read_single();
}

TEST_F(TopMemoryTestbench, Original_PipelinePassthrough) {
    test_basic_passthrough_pipeline();
}

TEST_F(TopMemoryTestbench, Original_ResetClearsWRegister) {
    test_reset_clears_W_register();
}

TEST_F(TopMemoryTestbench, BasicMemoryWriteRead) {
    test_BasicMemoryWriteRead();
}

TEST_F(TopMemoryTestbench, MultipleWritesDifferentAddresses) {
    test_MultipleWritesDifferentAddresses();
}

TEST_F(TopMemoryTestbench, MW_RegisterPassthroughAndReset) {
    test_MW_passthrough_and_reset();
}

TEST_F(TopMemoryTestbench, AddressAlignmentAndBoundary) {
    test_AddressAlignmentAndBoundary();
}

TEST_F(TopMemoryTestbench, ReadBeforeWrite_DefaultZero) {
    test_ReadBeforeWrite();
}

TEST_F(TopMemoryTestbench, ResultSrcPassthrough) {
    test_ResultSrc_passthrough();
}
