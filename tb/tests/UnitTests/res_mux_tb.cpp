#include "res_mux_testbench.h"

unsigned int ticks = 0;

/*
Verifies correct deciding what value to write back 
to the register file after an instruction completes
According to value of ResultSrcW, aluresult, PC+4, or readdata will
be written back

This is in the WB stage of the pipeline.
*/

TEST_F(ResMuxTestbench, ALUResultMWB){
    ALUResultMWB();
}

TEST_F(ResMuxTestbench, ReadDataWWB){
    ReadDataWWB();
}

TEST_F(ResMuxTestbench, PCPlus4WWB){
    PCPlus4WWB();
}

TEST_F(ResMuxTestbench, InvalidResultSrcWWB){
    InvalidResultSrcWWB();
}
