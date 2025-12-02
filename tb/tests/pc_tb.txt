#include "pc_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
PC increments by +4 every rising edge
Reset immediately forces PC to 0 (async)
PCsrc correctly chooses between:
-Switching PCsrc mid-sequence works
-Reset always overrides normal behavior
*/

TEST_F(ProgramCounterTestbench, ResetandCorrectIncrofPC){
    test_ResetAndCorrectIncOfPC();
}

TEST_F(ProgramCounterTestbench, CorrectIncof4PC) {
    test_CorrectIncof4PC();
}

TEST_F(ProgramCounterTestbench, Branch_PCsourceBehaviour){
    test_Branch_PCsourceBehaviour();
}

TEST_F(ProgramCounterTestbench, PCSourceDynamicSwitch){
    test_PCSourceDynamicSwitch();
}

TEST_F(ProgramCounterTestbench, ResetOverrideIncPCBranchOffset){
    test_resetOverride();
}