#include "top_writeback_testbench.h"

unsigned int ticks = 0;

/*
 Tests:
 1) ALU result selection
 2) Load result selection
 3) PC+4 selection
 4) Default case -> zero
 5) RegWrite / Rd passthrough
 6) Stability when changing unselected inputs
 7) Randomized stress test
*/

TEST_F(TopWritebackTestbench, ALUResultSelection) {
    test_ALU_result_select();
}

TEST_F(TopWritebackTestbench, LoadResultSelection) {
    test_Load_result_select();
}

TEST_F(TopWritebackTestbench, PCPlus4Selection) {
    test_PCPlus4_select();
}

TEST_F(TopWritebackTestbench, DefaultCaseZero) {
    test_Default_case_zero();
}

TEST_F(TopWritebackTestbench, RegWriteAndRdPassthrough) {
    test_RegWrite_Rd_passthrough();
}

TEST_F(TopWritebackTestbench, StabilityOfUnselectedInputs) {
    test_Stability_of_unselected_inputs();
}

TEST_F(TopWritebackTestbench, RandomizedSelectionStress) {
    test_Randomized_selection_stress();
}
