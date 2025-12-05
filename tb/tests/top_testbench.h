#pragma once
#include "base_testbench.h"
#include <fstream>
#include <vector>
#include <string>
#include <cstdint>

/*

0ff00313: ADDI x6, x0, 0xFF
imm = 0x0FF
rs1 = x0
rd = x6
-->x6 = 255

00000513: ADDI x10, x0, 0
-->x10 = 0

00000593: ADDI x11, x0, 0
-->x11 = 0

00058513: ADDI x10, x11, 0
-->x10 = x11 = 0

00158593: ADDI x11, x11, 1
-->x11 += 1
-->x11 = 1

fe659ce3: (This is a branch BNE)
Opcode: 1100011 (branch)
funct3: 000 → BEQ
rs1: x11
rs2: x6
imm: -28 (0xFE6 → sign-extended)
-->BNE x11, x6, PC += (−28)
Since x11 = 1 and x6 = 255 → not equal, so branch NOT taken.

fe0318e3: (BEQ)
rs1: x6
rs2: x0
imm: -24
-->BEQ x6, x0, PC += (−24)
x6 = 255, x0 = 0 → not equal, so NOT taken.

Summary:
Initial values
x6 = 255
x10 = 0
x11 = 0

Then

x10 = x11 (still 0)
x11 = x11 + 1 → x11 = 1

Then

Two branches check:
BEQ x11, x6 → 1 == 255? → no
BEQ x6, x0 → 255 == 0? → no

So the PC just moves forward normally and ends.
This program requires us to keep track of register t0= x6, a0= x10, a1= x11
*/
class TopTestbench : public BaseTestbench {
public:
    uint8_t numberofins = 7;

    //we define a struct element to help us test the program.
    //we only care about the destination register, the expected value, if it's a branch 
    //and the expected program counter.
    //The above completely encapsulate the CPU behaviour, so no need to evaluate anything else

    struct ExpectedInstruction {
        int rd;             // destination register (0 = branch)
        int expected_val;   // value expected in that register (ignored for branch)
        bool is_branch;     // true if instruction is a branch
        int expected_pc;    // expected PC after instruction
    };

    //expected values
    std::vector<ExpectedInstruction> expected = {
    {6, 0xFF, false, 4},   // ADDI x6,x0,0xFF
    {10, 0x0, false, 8},   // ADDI x10,x0,0
    {11, 0x0, false, 12},  // ADDI x11,x0,0
    {10, 0x0, false, 16},  // ADDI x10,x11,0
    {11, 0x1, false, 20},  // ADDI x11,x11,1
    {0, 0x0, true, 12},    // BEQ x11,x6,-28 not taken // BNE x11, x6, -8
    {0, 0x0, true, 16}     // BEQ x6,x0,-24 not taken // BNE x6, x0, -8
};




    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void clock() {
        // Falling edge
        top->clk = 0;
        evaluate();
        // Rising edge
        top->clk = 1;
        evaluate();
    }

    void simcycles(int n) {
        for (int i = 0; i < n; i++) clock();
    }

    // Full integration test
    void IntegrationProgram() {
        initializeInputs();
        
        std::cout<<"----Initial instruction: " <<-1 << " curr PC:" <<top->pc_out<<" and PCSrc is: "<<top->PCSrc_testing<<" value"<<std::endl;
        std::cout<<"Curr regvalues. Reg6: " <<top->reg6<< " reg10: " <<top->a0<<" reg11: "<<top->reg11<<std::endl;
        std::cout<<""<<std::endl;
        for (int i = 0; i < numberofins; i++) {
            clock(); // execute next instruction
            std::cout<<"----Instruction # " <<(i+1) << " curr PC:" <<top->pc_out<<" and PCSrc is: "<<top->PCSrc_testing<<" value"<<std::endl;
            std::cout<<"Curr regvalues. Reg6: " <<top->reg6<< " reg10: " <<top->a0<<" reg11: "<<top->reg11<<std::endl;
            std::cout<<""<<std::endl;



            if (expected[i].is_branch) {
                EXPECT_EQ(top->pc_out, expected[i].expected_pc);
            } else {
                switch (expected[i].rd) {
                                       
                    case 6:  EXPECT_EQ(top->reg6, expected[i].expected_val); break;
                    case 10: EXPECT_EQ(top->a0, expected[i].expected_val); break;
                    case 11: EXPECT_EQ(top->reg11, expected[i].expected_val); break;
                    default: break;
                }
            }
        }
    }
};
