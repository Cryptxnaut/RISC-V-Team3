#include "FwdA_mux_testbench.h"

unsigned int ticks = 0;

/*
Verifies correct data forwarding/bypassing hardware for ALU src A
-Feeds the ALU the freshest possible value of register Rs1, even if value 
is not in reg file yet because still in pipeline

In pipeline, Rs1 exists in 3 stages:
E: (normal opn) RD1E: normal output of decode forwarded to execute stage.
Assumes normal operation, no hazard, no forwarding
M: (2cycles ahead) Rs1 is the ALU result from the previous instruction, now in the M stage.
W: (1cycle ahead) Rs1 is in the final write-back result in the Writeback stage.
Thus, 3 inputs to MUX.

Invalid should gen 0
Controlled by input ForwardAE, choosing which value is freshest.
*/



TEST_F(FwdAMuxTestbench, NormalPathForward00){
    NormalPath();
}

TEST_F(FwdAMuxTestbench, ForwardfromWBForward01){
    ForwardfromWB();
}

TEST_F(FwdAMuxTestbench, ForwardfromMForward10){
    ForwardfromM();
}

TEST_F(FwdAMuxTestbench, InvalidForwardAE){
    InvalidForwardAE();
}
