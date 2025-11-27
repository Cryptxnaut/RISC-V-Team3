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
    // ADDI example see above
    uint32_t instr = 0x00A50593;  // full 32-bit instruction
    uint32_t imm_input = (instr >> 7) & 0x1FFFFFF; // bits 31:7, 25 bits
    testImmediate(imm_input, 0b000, 0x0A);
}

TEST_F(SignExtendTestbench, ITypeImmediateNegative) {
    // ADDI x11, x10, -10
    // ImmSrc_i = bits [31:7] = 0x7F8302A
    // ImmSrc = 0b000 (I-type)
    // Expected output: -10 = 0xFFFFFFF6
    uint32_t instr = 0xFF652593;  // full 32-bit instruction
    uint32_t imm_input = (instr >> 7) & 0x1FFFFFF; // bits 31:7, 25 bits
    testImmediate(imm_input, 0b000, 0xFFFFFFF6);
}


TEST_F(SignExtendTestbench, STypeImmediatePositive) {
    // SW x1, 32(x2)
    uint32_t instr = 0x4020A023;  // full 32-bit instruction
    uint32_t imm_input = (instr >> 7) & 0x1FFFFFF; // bits 31:7 (25 bits)
    testImmediate(imm_input, 0b001, 0x00000020); // +16
}

TEST_F(SignExtendTestbench, STypeImmediateNegative) {
    // SW x1, 32(x2)
    uint32_t instr = 0xFE20A023;  // full 32-bit instruction for -16
    uint32_t imm_input = (instr >> 7) & 0x1FFFFFF; // bits 31:7
    testImmediate(imm_input, 0b001, 0xFFFFFFF0); // -16
}



TEST_F(SignExtendTestbench, BTypeImmediatePositive) {
    // BEQ x1, x2, offset 16
    uint32_t instr = 0x00208663;  // full 32-bit instruction
    uint32_t imm_input = (instr >> 7) & 0x1FFFFFF; // bits 31:7
    testImmediate(imm_input, 0b010, 0x00000010); // +16
}

TEST_F(SignExtendTestbench, BTypeImmediateNegative) {
    // BEQ x1, x2, offset -16
    uint32_t instr = 0xFFE08663;  // full 32-bit instruction for -16
    uint32_t imm_input = (instr >> 7) & 0x1FFFFFF; // bits 31:7
    testImmediate(imm_input, 0b010, 0xFFFFFFF0); // -16
}