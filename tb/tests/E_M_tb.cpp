#include "E_M_testbench.h"

unsigned int ticks = 0;

/*
Verifies correct behaviour of E_M reg
Just passing on values from Execute to Memory stage on clock PGT.
Unless reset is asserted
*/

TEST_F(EMRegTestbench, NormalRegTransferPGT){
    NormalRegTransferPGT(); 
}

TEST_F(EMRegTestbench, FlushClear){
    FlushClear(); 
}

TEST_F(EMRegTestbench, SecondCycleNoClear){
    SecondCycleNoClear(); 
}

