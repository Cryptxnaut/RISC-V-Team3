#include "control_unit_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
That, for I type instruction:
- PCSrc set to 0 so 4 by 4 increment, standard.
- Writes to register
- Uses the extended immediate and not the register, as this is an imm add
- Doesn't do twos complement
- Doesn't write to memory.

For S type:
- Doesn't write to register, instead writes to memory.
- Does adress calculation right

For B type:
- Subs for comparison

With all exceptions.
*/



TEST_F(ControlUnitTestbench, ItypeInstruction){
    test_ItypeInstruction();
}

TEST_F(ControlUnitTestbench, StypeInstruction){
    test_StypeInstruction();
}

TEST_F(ControlUnitTestbench, BtypeInstruction){
    test_BtypeInstruction();
}

//add R, J, R4 etc later...
TEST_F(ControlUnitTestbench, Default_UninitOpcode){
    test_IllegalOpcode();
}

