#pragma once
#include "base_testbench.h"

class SignExtendTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        top->ImmSrc_i = 0;
        top->ImmSrc = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    // Helper function to test one case
    void testImmediate(uint32_t instr_val, uint8_t imm_src, uint32_t expected) {
        top->ImmSrc_i = instr_val;
        top->ImmSrc = imm_src;
        evaluate();
        EXPECT_EQ(top->ImmSrc_o, expected);
    }
};
