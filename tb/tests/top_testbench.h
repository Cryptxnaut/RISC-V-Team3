#pragma once
#include "base_testbench.h"
#include <fstream>
#include <vector>
#include <string>
#include <cstdint>

class TopTestbench : public BaseTestbench {
public:
    uint8_t numberofins = 7;

    //we define a struct element to help us test the program.
    //we only care about the destination register, the expected value, if it's a branch 
    //and the expected program counter.
    //The above completely encapsulate the CPU behaviour, so no need to evaluate anything else
    struct ExpectedInstruction{
        int rd;
        int expected_val;
        bool is_branch;
        int expected_pc;
    };

    //all that is expected in a list of the struct elements. Note 74 is used as dummy value
    std::vector<ExpectedInstruction> expected = {
        {6, 0xFF, false, 4},
        {10, 0x0, false, 8},
        {11, 0x0, false, 12},
        {10, 0x5, false, 16},
        {11, 0x1, false, 20},
        {0, 0x0, true, 74},
        {0, 0x0, true, 74}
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

        for (int i = 0; i <numberofins; i++) {
            clock(); // execute instruction

            if (expected[i].is_branch) {
                EXPECT_EQ(top->pc_out, expected[i].expected_pc);
            } else {
                switch (expected[i].rd) {
                    case 6: EXPECT_EQ(top->reg6, expected[i].expected_val); break;
                    default:
                        break;
                }
            }
        }
    }
};
