#pragma once
#include "base_testbench.h"


class FwdAMuxTestbench : public BaseTestbench {
public:

    //sample values generation for testing/garbage values
    int RD1E_value = 0x553F00;
    int ResultW_value = 0xDE20;
    int ALUResultM_value = 0x451;

    void initializeInputs() override {
        top->RD1E = RD1E_value;
        top->ResultW = ResultW_value;
        top->ALUResultM = ALUResultM_value;
        top->ForwardAE = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void NormalPath() {
        initializeInputs();
        top->ForwardAE = 0b00;
        evaluate();
        EXPECT_EQ(top->SrcAE, RD1E_value);
    }

    void ForwardfromWB() {
        initializeInputs();
        top->ForwardAE = 0b01;
        evaluate();
        EXPECT_EQ(top->SrcAE, ResultW_value);
    }

    void ForwardfromM(){
        initializeInputs();
        top->ForwardAE = 0b10;
        evaluate();
        EXPECT_EQ(top->SrcAE, ALUResultM_value);
    }

    void InvalidForwardAE(){
        initializeInputs();
        top->ForwardAE = 0b11;
        evaluate();
        EXPECT_EQ(top->SrcAE, 0);
    }

};


