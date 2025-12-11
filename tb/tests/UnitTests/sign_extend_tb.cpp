#include "sign_extend_testbench.h"

unsigned int ticks = 0;
//tests for extend. Assembly instructions. Sample calculation of the 31:7 slice, not detailed for all tests:


//Test for I type, adding an immediate:
//ADDI x11, x10, 10 : 0x00A50593 so 0b 0000 0000 1010 0101 0000 0101 1001 0011
//funct3: [14:12] = 000 : I type
//extend block recieves [31:7] so 0b 0000 0000 1010 0101 0000 0101 1 = 0x0014A0B
//expected output: x11=0+10 (x10 not initialised) = 10 = 0x0A
//Hence field1: 0x0014A0B

//In the tests we use instr >> 7 & 01FFFFFF to only push out the 7 LSB, and then get the 25 LSB, which is equivalent to [31:7]

TEST_F(SignExtendTestbench, ITypeImmediatePositive) {
    // ADDI example see above: ADDI x11, x10, 10
    testImmediate(0x00A50593, 0b00, 0x0A);
}

TEST_F(SignExtendTestbench, ITypeImmediateNegative) {
    // ADDI x11, x10, -10
    // ImmSrc_i = bits [31:7] = 0x7F8302A
    // ImmSrc = 0b000 (I-type)
    // Expected output: -10 = 0xFFFFFFF6
    testImmediate(0xFF652593, 0b00, 0xFFFFFFF6);
}


TEST_F(SignExtendTestbench, STypeImmediatePositive) {
    //sw t0, 5(t6)
    testImmediate(0x005FA2A3, 0b01, 0x05); // match module output
}


TEST_F(SignExtendTestbench, STypeImmediateNegative) {
    // SW x13, -12(x14) or similar
    testImmediate(0xFED72A23, 0b01, 0xFFFFFFF4); // pass full instr
}


TEST_F(SignExtendTestbench, BTypeImmediatePositive) {
    // BEQ x1, x2, 16
    testImmediate(0x00208863, 0b10, 0x00000010); // +16
}

TEST_F(SignExtendTestbench, BTypeImmediateNegative) {
    // BEQ x1, x2, offset -16 
    //note FFE0 instead of FFF0 to compensate for the shifting in the sv module. (adding 1'b0 at the end)
    testImmediate(0xFE2080E3, 0b10, 0xFFFFFFE0); 
}

TEST_F(SignExtendTestbench, UTypeImmediatePositive) {
    // LUI x5, 0x12345
    testImmediate(0x123452B7, 0b11, 0x12345000);
}

TEST_F(SignExtendTestbench, UTypeImmediateNegative) {
    // LUI x5, 0xF2345   (negative imm)
    testImmediate(0xF23452B7, 0b11, 0xF2345000);
}

TEST_F(SignExtendTestbench, JTypeImmediatePositive) {
    // JAL x1, +0x123456
    //sign extend
    testImmediate(0x123450EF, 0b11, 0x00045922);
}

TEST_F(SignExtendTestbench, JTypeImmediateNegative) {
    // JAL x1, -0x123456
        //sign extend
    testImmediate(0xEDCBA0EF, 0b11, 0xFFFBA6DC);
}




