#include "top_execute_testbench.h"

unsigned int ticks = 0;

/*
Tests:
1) ALU operations
2) ALUSrc immediate selection
3) Forwarding A/B
4) PC target + BEQ/BNE/JUMP
5) E→M register + async reset
6) ALU boundary values
7) Forwarding priority test
8) Branch corner cases
9) Multi-cycle forwarding chain
10) Randomized E_M integrity test
*/

TEST_F(TopExecuteTestbench, ALUOperations) {
    test_ALU_operations();
}

TEST_F(TopExecuteTestbench, ALUSrcImmediate) {
    test_ALUSrc_immediate();
}

TEST_F(TopExecuteTestbench, ForwardingBehavior) {
    test_Forwarding();
}

TEST_F(TopExecuteTestbench, PCtargetAndBranchLogic) {
    test_PCtarget_and_branch_logic();
}

TEST_F(TopExecuteTestbench, E_M_RegisterAndReset) {
    test_EM_register_and_reset();
}

TEST_F(TopExecuteTestbench, ALUBoundaryValues) {
    test_ALU_boundary_values();
}

TEST_F(TopExecuteTestbench, ForwardingPriority) {
    test_Forwarding_priority();
}

TEST_F(TopExecuteTestbench, BranchCornerCases) {
    test_branch_corner_cases();
}

TEST_F(TopExecuteTestbench, MultiCycleForwardingChain) {
    test_multi_cycle_forwarding_chain();
}

TEST_F(TopExecuteTestbench, EMRandomizedIntegrity) {
    test_EM_randomized_integrity();
}
