#pragma once
#include "base_testbench.h"

class AluSrcTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        top->regOp2 = 0;
        top->ImmOp = 0;
        top->ALUsrc = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void ALUsrc0PassRegOp2() {
        initializeInputs();
        top->regOp2 = 10;
        top->ImmOp = 20;
        top-> ALUsrc = 0;
        evaluate();
        EXPECT_EQ(top->ALUop2, top->regOp2);
    }

    void ALUsrc1PassImmOp() {
        initializeInputs();
        top->regOp2 = 15;
        top->ImmOp = 25;
        top-> ALUsrc = 1;
        evaluate();
        EXPECT_EQ(top->ALUop2, top->ImmOp);
    }

    //test vectors (batch of 100) for extra robustness in testing
    void ALURandomVectors() {
    for (int i = 0; i < 100; i++) {   
        initializeInputs();

        // generate random 32-bit inputs
        uint32_t regVal = rand() & 0xFFFFFFFF;
        uint32_t immVal = rand() & 0xFFFFFFFF;
        uint32_t sel = rand() % 2;   // ALUsrc = 0 or 1

        top->regOp2 = regVal;
        top->ImmOp = immVal;
        top->ALUsrc = sel;

        evaluate();

        // check the output
        uint32_t expected = (sel == 0) ? regVal : immVal;
        EXPECT_EQ(top->ALUop2, expected);
        }
    }

};


