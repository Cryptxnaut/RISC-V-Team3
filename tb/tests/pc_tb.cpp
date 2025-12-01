#include "pc_testbench.h"

unsigned int ticks = 0;
//tests for extend. Assembly instructions. Sample calculation of the 31:7 slice, not detailed for all tests:
TEST_F(ProgramCounterTestbench, ResetandCorrectIncrofPC){
    test_ResetAndCorrectIncOfPC();
}

TEST_F(ProgramCounterTestbench, ResetDEBUG){
    testResetAtPosedge();
}
