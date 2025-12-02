#include "alu_top_testbench.h"

unsigned int ticks = 0;

/*
Verifies:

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
    WritetoMultipleRegsRead();
}
