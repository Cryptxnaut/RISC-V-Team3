#pragma once
#include "base_testbench.h"
#include <fstream>
#include <vector>
#include <string>
#include <cstdint>

/*
Top-level decode stage testbench.
Verifies:
• Register file read-through
• Control unit decode correctness
• Immediate generation
• Pipeline register propagation
• Branch decision forwarding
*/

class TopDecodeTestbench : public BaseTestbench {
public:
    uint8_t numberofins = 7;

    // Expected behaviour per instruction
    struct ExpectedInstruction {
        int rd;             // destination register (ignored for branch)
        int expected_val;   // expected data in register (ignored for branch)
        bool is_branch;     // true if instruction is a branch
        int expected_pc;    // expected PC after instruction
    };

    // Expected results for your 7-instruction test program
    std::vector<ExpectedInstruction> expected = {
        {6,  0xFF, false, 4},   // ADDI x6,  x0, 0xFF
        {10, 0x0,  false, 8},   // ADDI x10, x0, 0
        {11, 0x0,  false, 12},  // ADDI x11, x0, 0
        {10, 0x0,  false, 16},  // ADDI x10, x11, 0
        {11, 0x1,  false, 20},  // ADDI x11, x11, 1
        {0,  0x0,  true,  24},  // BEQ x11,x6,-28  (not taken)
        {0,  0x0,  true,  28}   // BEQ x6,x0,-24   (not taken)
    };

    // -------------------------------------------------------
    //                Utility functions
    // -------------------------------------------------------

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
        top->clk = 0;
        evaluate();
        top->clk = 1;
        evaluate();
    }

    void simcycles(int n) {
        for (int i = 0; i < n; i++)
            clock();
    }

    // -------------------------------------------------------
    //             Main integration test program
    // -------------------------------------------------------

    void IntegrationProgram() {
        initializeInputs();

        std::cout << "----Initial instruction: " << -1
                  << "   PC:" << top->pc_out
                  << "   PCSrc:" << top->PCSrc_testing
                  << "\nReg6:" << top->reg6
                  << "  Reg10(a0):" << top->a0
                  << "  Reg11:" << top->reg11 << "\n\n";

        for (int i = 0; i < numberofins; i++) {

            clock();   // execute next instruction

            std::cout << "----Instruction #" << (i + 1)
                      << "   PC:" << top->pc_out
                      << "   PCSrc:" << top->PCSrc_testing << "\n"
                      << "Reg6:" << top->reg6
                      << "  Reg10(a0):" << top->a0
                      << "  Reg11:" << top->reg11 << "\n\n";

            // Branch instruction
            if (expected[i].is_branch) {
                EXPECT_EQ(top->pc_out, expected[i].expected_pc);
                continue;
            }

            // Non-branch: check register writeback
            switch (expected[i].rd) {
                case 6:  EXPECT_EQ(top->reg6, expected[i].expected_val); break;
                case 10: EXPECT_EQ(top->a0,   expected[i].expected_val); break;
                case 11: EXPECT_EQ(top->reg11, expected[i].expected_val); break;
                default: break;
            }
        }
    }
};
