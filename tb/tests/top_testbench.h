#pragma once
#include "base_testbench.h"


class TopTestbench : public BaseTestbench {
public:

    int OPCODE_OPIMM  = 0b0010011;  // addi
    int OPCODE_STORE  = 0b0100011;  // sw
    int OPCODE_BRANCH = 0b1100011;  // beq / bne
    
    void initializeInputs() override {
        top->opcode = 0;
        top->funct3 = 0;
        top->funct7 = 0;
        top->EQ = 0;
    }


    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }


    void test_ItypeInstruction() {
        initializeInputs();
        top->opcode = OPCODE_OPIMM;
        top->funct3 = 0b000;
        top->funct7 = 4;
        top->EQ = 0;
        evaluate();
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUSrc, 1);
        EXPECT_EQ(top->ImmSrc, 0);
        EXPECT_EQ(top->PCSrc, 0);
        EXPECT_EQ(top->ALUctrl, 0);
        EXPECT_EQ(top->ResultSrc, 0);
        EXPECT_EQ(top->MemWrite, 0);
    }

    void test_StypeInstruction(){
        initializeInputs();
        top->opcode = OPCODE_STORE;
        top->funct3 = 4;
        top->funct7 = 4;
        top->funct7 = 0;
        evaluate();
        EXPECT_EQ(top->RegWrite, 0);
        EXPECT_EQ(top->ALUSrc, 1);
        EXPECT_EQ(top->ImmSrc, 1);
        EXPECT_EQ(top->PCSrc, 0);
        EXPECT_EQ(top->ALUctrl, 0);
        EXPECT_EQ(top->ResultSrc, 0);
        EXPECT_EQ(top->MemWrite, 1);
    }

    void test_BtypeInstruction(){

        top->opcode = OPCODE_BRANCH;
        top->funct3 = 0;
        top->EQ = 0;
        evaluate();
        EXPECT_EQ(top->PCSrc, 0);

        top->EQ = 1;
        evaluate();
        EXPECT_EQ(top->PCSrc, 1);

        top->funct3 = 1;
        top->EQ=0;
        evaluate();
        EXPECT_EQ(top->PCSrc, 1);

        top->EQ = 1;
        evaluate();
        EXPECT_EQ(top->PCSrc, 0);

        EXPECT_EQ(top->RegWrite, 0);
        EXPECT_EQ(top->ALUSrc, 0);
        EXPECT_EQ(top->ImmSrc, 2);
        EXPECT_EQ(top->ALUctrl, 1);

        EXPECT_EQ(top->ResultSrc, 0);
        EXPECT_EQ(top->MemWrite, 0);
    }

    void test_IllegalOpcode(){
        top->opcode = 4;
        evaluate();
        EXPECT_EQ(top->RegWrite, 0);
        EXPECT_EQ(top->ALUSrc, 0);
        EXPECT_EQ(top->ImmSrc, 0);
        EXPECT_EQ(top->PCSrc, 0);
        EXPECT_EQ(top->ALUctrl, 0);
        EXPECT_EQ(top->ResultSrc, 0);
        EXPECT_EQ(top->MemWrite, 0);
    }

};


