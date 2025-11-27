#include "sign_extend_testbench.h"

unsigned int ticks = 0;
//tests for extend. Assembly instruction 
//Test for I type, adding an immediate:
//ADDI x11, x10, -1 = 
TEST_F(SignExtendTestbench, ITypeImmediate) {
    // Example: ADDI x11, x10, 10 (12-bit immediate = 0xFFF)
    testImmediate(0x00A50593, 0b000, 0x0A);
}

TEST_F(SignExtendTestbench, STypeImmediate) {
    // Example: SW x11, 8(x10)
    // imm[11:5]=0, imm[4:0]=8 -> 0x008
    testImmediate(0x10A5A423, 0b001, 0x8); // calculate actual expected
}

TEST_F(SignExtendTestbench, BTypeImmediate) {
    // Example: BEQ x1, x2, offset 16
    // imm[12]=0, imm[10:5]=0, imm[4:1]=0, imm[11]=0
    testImmediate(0x00208663, 0b010, 0x00000010); // adjust for actual bit rearrangement
}


