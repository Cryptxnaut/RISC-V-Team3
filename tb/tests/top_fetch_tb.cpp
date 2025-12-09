#include "top_fetch_testbench.h"

unsigned int ticks = 0;

/*
Tests:
1. Normal PC increment and pipeline propagation
2. Instruction memory correctness
3. Branching via PCSrcE and PCTargetE
4. Stalling (StallF freezes fetch; StallD freezes IF/ID)
5. Flushing F/D pipeline register
6. Asynchronous reset clears BOTH registers immediately
*/

TEST_F(TopFetchTestbench, NormalPCIncrementAndPipelineCapture) {
    test_NormalPCIncrementAndPipelineCapture();
}

TEST_F(TopFetchTestbench, InstructionMemoryReadCorrectness) {
    test_InstructionMemoryReadCorrectness();
}

TEST_F(TopFetchTestbench, BranchingBehaviour) {
    test_BranchingBehaviour();
}

TEST_F(TopFetchTestbench, StallBehaviour_PC_and_Pipeline) {
    test_StallBehaviour_PC_and_Pipeline();
}

TEST_F(TopFetchTestbench, FlushPipelineRegister) {
    test_FlushPipelineRegister();
}

TEST_F(TopFetchTestbench, AsynchronousResetOverridesEverything) {
    test_AsynchronousResetOverridesEverything();
}
