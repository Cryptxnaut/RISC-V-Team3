#pragma once
#include "base_testbench.h"


class FwdBMuxTestbench : public BaseTestbench {
public:

    //sample values generation for testing/garbage values
    int RD2E_value = 0x553F00;
    int ResultW_value = 0xDE20;
    int ALUResultM_value = 0x451;

    void initializeInputs() override {
        top->RD2E = RD2E_value;
        top->ResultW = ResultW_value;
        top->ALUResultM = ALUResultM_value;
        top->ForwardBE = 0;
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
        top->ForwardBE = 0b00;
        evaluate();
        EXPECT_EQ(top->WriteDataE, RD2E_value);
    }

    void ForwardfromWB() {
        initializeInputs();
        top->ForwardBE = 0b01;
        evaluate();
        EXPECT_EQ(top->WriteDataE, ResultW_value);
    }

    void ForwardfromM(){
        initializeInputs();
        top->ForwardBE = 0b10;
        evaluate();
        EXPECT_EQ(top->WriteDataE, ALUResultM_value);
    }

    void InvalidForwardBE(){
        initializeInputs();
        top->ForwardBE = 0b11;
        evaluate();
        EXPECT_EQ(top->WriteDataE, 0);
    }

};


