#pragma once
#include "base_testbench.h"
#include <fstream>
#include <vector>
#include <string>


class AluTopTestbench : public BaseTestbench {
public:
    // Registers from reg_file.mem
    std::vector<uint32_t> initial_regs;
    std::string line;
    AluTopTestbench() {
        std::ifstream infile("../rtl/alu/reg_file.mem");  // careful here!!
        while (std::getline(infile, line)) {
            if (line.empty()) continue;
            uint32_t val = std::stoul(line, nullptr, 16);
            initial_regs.push_back(val);
        }
        while (initial_regs.size() < 32) initial_regs.push_back(0);
    }

    void initializeInputs() {
        top->clk      = 0;
        top->RegWrite = 0;
        top->ALUsrc   = 0;
        top->rs1      = 0;
        top->rs2      = 0;
        top->rd       = 0;
        top->ImmOp    = 0;
        top->ALUctrl  = 0;
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void clock() {
        top->clk = 0;
        evaluate();
        top->clk = 1;
        evaluate();
    }

    void simcycles(int n) {
        for (int i = 0; i < n; i++) clock();
    }


    void WriteToRegReadBack() {
        initializeInputs();
        top->rd       = 1;
        top->RegWrite = 1;
        top->ALUsrc   = 1;  // use immediate
        top->ALUctrl  = 0;  // ADD
        top->ImmOp    = 42;

        clock();
        EXPECT_EQ(top->ALUout, 42); // output should match immediate
    }

    void ALUSourceMux() {
        initializeInputs();
        top->rs2    = 2;
        top->ImmOp  = 0xF;

        // Using register value
        top->ALUsrc = 0;
        clock();
        EXPECT_EQ(top->ALUout, initial_regs[2]); // ALU adds rs1 + rs2 = 0 + 2

        // Using immediate
        top->ALUsrc = 1;
        clock();
        EXPECT_EQ(top->ALUout, 0xF); // ALU adds rs1 + ImmOp = 0 + 0xF
    }

    void ALUOperations() {
        initializeInputs();

        // write values into registers 
        // Write 6 to register 1
        top->rd       = 1;
        top->RegWrite = 1;
        top->ALUsrc   = 1;   // write immediate
        top->ImmOp    = 6;
        clock();

        // Write 54 to register 2
        top->rd       = 2;
        top->ImmOp    = 54;
        clock();

        // Now read from registers: rs1=1, rs2=2
        top->rs1      = 1;
        top->rs2      = 2;
        top->ALUsrc   = 0;   // use register value
        top->RegWrite = 0;   // no write

        // ADD
        top->ALUctrl = 0; // ADD
        clock();
        EXPECT_EQ(top->ALUout, 60);

        // SUB
        top->ALUctrl = 1; // SUB
        clock();
        EXPECT_EQ(top->ALUout, -48); // 6 - 54

        // AND
        top->ALUctrl = 2; // AND
        clock();
        EXPECT_EQ(top->ALUout, 6 & 54);

        // OR
        top->ALUctrl = 3; // OR
        clock();
        EXPECT_EQ(top->ALUout, 6 | 54);

        // EQ flag: write same value to registers 3 and 4
        // Write 42 to reg3
        top->rd       = 3;
        top->RegWrite = 1;
        top->ALUsrc   = 1;
        top->ImmOp    = 42;
        clock();

        // Write 42 to reg4
        top->rd       = 4;
        top->ImmOp    = 42;
        clock();

        // Compare reg3 and reg4
        top->rs1      = 3;
        top->rs2      = 4;
        top->ALUsrc   = 0;
        top->RegWrite = 0;
        top->ALUctrl  = 1; // SUB for EQ
        clock();
        EXPECT_EQ(top->EQ, 1);
    }


    void WriteMultipleRegs() {
        // Example: write multiple values sequentially
        initializeInputs();

        // Write 1 to rd=1
        top->rd       = 1;
        top->RegWrite = 1;
        top->ALUsrc   = 1;
        top->ALUctrl  = 0;
        top->ImmOp    = 123;
        clock();
        EXPECT_EQ(top->ALUout, 123);

        // Write 2 to rd=2
        top->rd       = 2;
        top->ImmOp    = 456;
        clock();
        EXPECT_EQ(top->ALUout, 456);
    }
};
