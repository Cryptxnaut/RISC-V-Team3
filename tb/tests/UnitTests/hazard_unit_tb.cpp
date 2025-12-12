#include "hazard_unit_testbench.h"

unsigned int ticks = 0;

/*
Verifies correct data forwarding/bypassing hardware for ALU src B, same as src A
-Feeds the ALU the freshest possible value of register Rs2, even if value 
is not in reg file yet because still in pipeline

In pipeline, Rs2 exists in 3 stages:
E: (normal opn) RD2E: normal output of decode forwarded to execute stage.
Assumes normal operation, no hazard, no forwarding
M: (2cycles ahead) Rs2 is the ALU result from the previous instruction, now in the M stage.
W: (1cycle ahead) Rs2 is in the final write-back result in the Writeback stage.
Thus, 3 inputs to MUX.

Invalid should gen 0
Controlled by input ForwardBE, choosing which value is freshest.
*/



TEST_F(FwdBMuxTestbench, NormalPathForward00){
    NormalPath();
}

TEST_F(FwdBMuxTestbench, ForwardfromWBForward01){
    ForwardfromWB();
}

TEST_F(FwdBMuxTestbench, ForwardfromMForward10){
    ForwardfromM();
}

TEST_F(FwdBMuxTestbench, InvalidForwardBE){
    InvalidForwardBE();
}
