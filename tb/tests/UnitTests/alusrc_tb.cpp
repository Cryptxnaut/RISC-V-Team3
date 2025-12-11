#include "alusrc_testbench.h"

unsigned int ticks = 0;

/*
Verifies:
-That if ALUSrc=1, the ImmExt immediate is chosen for the ALU computation
-That if ALUSrc=0, the RD2 register from Register file is chosen for ALU computation
*/

TEST_F(AluSrcTestbench, ALUsrc0PassRegOp2){
    ALUsrc0PassRegOp2();
}

TEST_F(AluSrcTestbench, ALUsrc1PassImmOp){
    ALUsrc1PassImmOp();
}

TEST_F(AluSrcTestbench, ALURandomVectors){
    ALURandomVectors();
}







