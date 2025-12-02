#include "instr_mem_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
-1st instruction read correctly
-2nd instruction read correctly
-Middle (100th) instruction read correctly
-Last instruction read correctly
-Correct out of bounds handling
*/



TEST_F(InstrMemTestbench, ROM_FirstInstructionRead){
    ROM_FirstInstruction();
}

TEST_F(InstrMemTestbench, ROM_SecondInstructionRead){
    ROM_SecondInstruction();
}

TEST_F(InstrMemTestbench, ROM_MiddleInstructionRead){
    ROM_MiddleInstruction();
}

TEST_F(InstrMemTestbench, ROM_LastInstructionRead){
    ROM_LastInstruction();
}

TEST_F(InstrMemTestbench, ROM_OutOfBounds){
    ROM_OutOfBounds();
}



