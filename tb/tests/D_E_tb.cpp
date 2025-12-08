#include "D_E_testbench.h"

unsigned int ticks = 0;

/*
Verifies correct behaviour of D_E reg
Just passing on values from Decode to Execute stage on clock PGT.
Unless clear is asserted
*/

TEST_F(DERegTestbench, NormalRegTransferPGT){
    NormalRegTransferPGT(); //is imm add
}

TEST_F(DERegTestbench, FlushClear){
    FlushClear(); //is imm add
}

TEST_F(DERegTestbench, NoUpdateWhenClear){
    NoUpdateWhenClear(); //is imm add
}

TEST_F(DERegTestbench, SecondCycleNoClear){
    SecondCycleNoClear(); //is imm add
}

