#pragma once
#include "base_testbench.h"

// Note: when value is set to 4, this is a dummy for a don't care value
class ControlUnitTestbench : public BaseTestbench {
public:

    int OPCODE_OPIMM  = 0b0010011;  // ADDI, ANDI, ORI, SLTI
    int OPCODE_STORE  = 0b0100011;  // SW
    int OPCODE_BRANCH = 0b1100011;  // BEQ / BNE
    int OPCODE_LUI      = 0b0110111;   // LUI
    int OPCODE_AUIPC    = 0b0010111;   // AUIPC
    int OPCODE_JAL      = 0b1101111;   // JAL
    int OPCODE_JALR     = 0b1100111;   // JALR
    int OPCODE_LOAD     = 0b0000011;   // LW
    int OPCODE_OP       = 0b0110011;   // R-type ALU

    void initializeInputs() override {
        top->opcode = 0;
        top->funct3 = 0;
        top->funct7 = 0;
    }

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

        // ADDI
        top->funct3 = 0b000;
        evaluate();
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUSrc, 1);
        EXPECT_EQ(top->ImmSrc, 0);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 0);
        EXPECT_EQ(top->ALUctrl, 0b000);

        // ANDI
        top->funct3 = 0b111;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b010);

        // ORI
        top->funct3 = 0b110;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b011);

        // SLTI
        top->funct3 = 0b010;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b100);
    }

    void test_LWInstruction() {
        initializeInputs();
        top->opcode = OPCODE_LOAD;
        top->funct3 = 0b010; // LW
        evaluate();
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUSrc, 1);
        EXPECT_EQ(top->ImmSrc, 0b00);
        EXPECT_EQ(top->ALUctrl, 0b000);
        EXPECT_EQ(top->ResultSrc, 1);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 0);
        EXPECT_EQ(top->MemWrite, 0);
    }

    void test_StypeInstruction() {
        initializeInputs();
        top->opcode = OPCODE_STORE;
        top->funct3 = 0b010; // SW
        evaluate();
        EXPECT_EQ(top->RegWrite, 0);
        EXPECT_EQ(top->ALUSrc, 1);
        EXPECT_EQ(top->ImmSrc, 0b01);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 0);
        EXPECT_EQ(top->ALUctrl, 0b000);
        EXPECT_EQ(top->MemWrite, 1);
    }

    void test_BtypeInstruction() {
        initializeInputs();
        top->opcode = OPCODE_BRANCH;

        // BEQ
        top->funct3 = 0b000;
  
        evaluate();
        EXPECT_EQ(top->Branch, 0);

        evaluate();
        EXPECT_EQ(top->Branch, 1);

        // BNE
        top->funct3 = 0b001;
 
        evaluate();
        EXPECT_EQ(top->Branch, 1);

        evaluate();
        EXPECT_EQ(top->Branch, 0);

        EXPECT_EQ(top->RegWrite, 0);
        EXPECT_EQ(top->ALUSrc, 0);
        EXPECT_EQ(top->ImmSrc, 0b10);
        EXPECT_EQ(top->ALUctrl, 0b001); // SUB for branch comparison
        EXPECT_EQ(top->Jump, 0);
    }

    void test_RtypeInstruction() {
        initializeInputs();
        top->opcode = OPCODE_OP;

        // ADD
        top->funct3 = 0b000;
        top->funct7 = 0b0000000;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b000);
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUSrc, 0);
        EXPECT_EQ(top->ImmSrc, 0);
        EXPECT_EQ(top->MemWrite, 0);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 0);

        // SUB
        top->funct7 = 0b0100000;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b001);

        // AND
        top->funct3 = 0b111;
        top->funct7 = 0b0000000;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b010);

        // OR
        top->funct3 = 0b110;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b011);

        // SLT
        top->funct3 = 0b010;
        evaluate();
        EXPECT_EQ(top->ALUctrl, 0b100);
    }

    void test_LUIInstruction() {
        initializeInputs();
        top->opcode = OPCODE_LUI;
        evaluate();
        EXPECT_EQ(top->ImmSrc, 0b11);
        EXPECT_EQ(top->ALUSrc, 0);
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUctrl, 0b000);
        EXPECT_EQ(top->ResultSrc, 0b00);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 0);
    }

    void test_AUIPCInstruction() {
        initializeInputs();
        top->opcode = OPCODE_AUIPC;
        evaluate();
        EXPECT_EQ(top->ImmSrc, 0b11);
        EXPECT_EQ(top->ALUSrc, 1);
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUctrl, 0b000);
        EXPECT_EQ(top->ResultSrc, 0b00);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 0);
    }

    void test_JALInstruction() {
        initializeInputs();
        top->opcode = OPCODE_JAL;
        evaluate();
        EXPECT_EQ(top->ImmSrc, 0b11);
        EXPECT_EQ(top->ALUSrc, 0);
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUctrl, 0b000);
        EXPECT_EQ(top->ResultSrc, 0b10);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 1);
    }

    void test_JALRInstruction() {
        initializeInputs();
        top->opcode = OPCODE_JALR;
        evaluate();
        EXPECT_EQ(top->ImmSrc, 0b00);
        EXPECT_EQ(top->ALUSrc, 1);
        EXPECT_EQ(top->RegWrite, 1);
        EXPECT_EQ(top->ALUctrl, 0b000);
        EXPECT_EQ(top->ResultSrc, 0b10);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 1);
    }

    void test_IllegalOpcode() {
        initializeInputs();
        top->opcode = 0b1111111; // illegal opcode
        evaluate();
        EXPECT_EQ(top->RegWrite, 0);
        EXPECT_EQ(top->ALUSrc, 0);
        EXPECT_EQ(top->ImmSrc, 0);
        EXPECT_EQ(top->Branch, 0);
        EXPECT_EQ(top->Jump, 0);
        EXPECT_EQ(top->ALUctrl, 0);
    }
};
