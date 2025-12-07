#include "F_D_testbench.h"

unsigned int ticks = 0;

/*
Verifies correct behaviour of E_M reg
Just passing on values from Execute to Memory stage on clock PGT.
Unless reset is asserted
*/

TEST_F(FDRegTestbench, NormalRegTransferPGT){
    NormalRegTransferPGT(); 
}

TEST_F(FDRegTestbench, NoUpdateWhenDisabled){
    NoUpdateWhenDisabled(); 
}

TEST_F(FDRegTestbench, SecondCycleEnable){
    SecondCycleEnable(); 
}

