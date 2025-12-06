#include "cu_pipeline_testbench.h"

unsigned int ticks = 0;

/*
Verifies same of for control unit, removing EQ flag:
That, for I type instruction:
- PCSrc set to 0 so 4 by 4 increment, standard.
- Writes to register
- Uses the extended immediate and not the register, as this is an imm add
- Doesn't do twos complement
- Doesn't write to memory.
- Can preform Load Word

For S type:
- Doesn't write to register, instead writes to memory.
- Does adress calculation right

For B type:
- Subs for comparison

For Loads:


With all exceptions.
*/

//add R4

TEST_F(ControlUnitTestbench, ItypeInstruction){
    test_ItypeInstruction(); //is imm add
}

TEST_F(ControlUnitTestbench, StypeInstruction){
    test_StypeInstruction();
}

TEST_F(ControlUnitTestbench, BtypeInstruction){
    test_BtypeInstruction();
}

TEST_F(ControlUnitTestbench, LWInstruction){
    test_LWInstruction();
}

TEST_F(ControlUnitTestbench, RtypeInstruction){
    test_RtypeInstruction();
}

TEST_F(ControlUnitTestbench, LUIInstruction){
    test_LUIInstruction();
}

TEST_F(ControlUnitTestbench, AUIPCInstruction){
    test_AUIPCInstruction();
}

TEST_F(ControlUnitTestbench, JALInstruction){
    test_JALInstruction();
}

TEST_F(ControlUnitTestbench, JALRInstruction){
    test_JALRInstruction();
}

TEST_F(ControlUnitTestbench, IllegalOpcode){
    test_IllegalOpcode();
}
