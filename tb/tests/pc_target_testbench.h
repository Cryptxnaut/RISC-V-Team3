#pragma once
#include "base_testbench.h"

class PCTargetTestbench : public BaseTestbench {
public:

    void initializeInputs() override {
        top->SignImm = 0;
        top->PC      = 0;
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    // Simple helper: set inputs + evaluate
    void runCase(int pc, int imm, int expected) {
        top->PC      = pc;
        top->SignImm = imm;

        evaluate();
        EXPECT_EQ(top->PCTarget, expected);
    }

    void test_AddPositiveImmediate() {
        initializeInputs();
        runCase(100, 20, 120);
    }

    void test_AddNegativeImmediate() {
        initializeInputs();
        runCase(200, -8, 192);
    }

    void test_ZeroImmediate() {
        initializeInputs();
        runCase(50, 0, 50);
    }

    void test_LargeValues() {
        initializeInputs();
        runCase(0xFFFFFF00, 0x100, 0x100000000ULL & 0xFFFFFFFF);  
    }

    void test_MultipleSequentialCases() {
        initializeInputs();

        runCase(0, 4, 4);
        runCase(4, 4, 8);
        runCase(8, -4, 4);
        runCase(4, 100, 104);
    }
};
