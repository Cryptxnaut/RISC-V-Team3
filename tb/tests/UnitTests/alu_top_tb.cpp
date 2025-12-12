#include "alu_top_testbench.h"

unsigned int ticks = 0;

/*
Verifies: functionality for the whole ALU block, ie:
- Register file write/readback
- ALUsrc operand mux (register vs immediate)
- ALU operations (ADD, SUB, AND, OR)
*/

TEST_F(AluTopTestbench, WriteToRegReadBack){
    WriteToRegReadBack();
}

TEST_F(AluTopTestbench, ALUSourceMux) {
    ALUSourceMux();
}

TEST_F(AluTopTestbench, ALUOperations){
    ALUOperations();
}

TEST_F(AluTopTestbench, WritetoMultipleRegsRead){
    WriteMultipleRegs();
}
