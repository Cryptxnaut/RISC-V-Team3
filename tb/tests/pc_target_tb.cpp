#include "pc_target_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
PCTarget = PC + SignImm
Positive immediates produce correct forward targets
Negative immediates subtract correctly from PC
Zero immediate leaves PC unchanged
Large boundary values behave properly
Sequential updates generate correct cumulative results
*/

TEST_F(PCTargetTestbench, AddPositiveImmediate){
    test_AddPositiveImmediate();
}

TEST_F(PCTargetTestbench, AddNegativeImmediate){
    test_AddNegativeImmediate();
}

TEST_F(PCTargetTestbench, ZeroImmediate){
    test_ZeroImmediate();
}

TEST_F(PCTargetTestbench, LargeValueComputation){
    test_LargeValues();
}

TEST_F(PCTargetTestbench, SequentialTargetCalculations){
    test_MultipleSequentialCases();
}
