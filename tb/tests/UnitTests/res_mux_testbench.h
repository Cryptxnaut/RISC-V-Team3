#pragma once
#include "base_testbench.h"


class ResMuxTestbench : public BaseTestbench {
public:

    //sample values generation for testing/garbage values
    int ReadDataW_value = 0x553F00;
    int ALUResultM_value = 0xDE20;
    int PCPlus4W_value = 0x451;

    void initializeInputs() override {
        top->ReadDataW = ReadDataW_value;
        top->ALUResultM = ALUResultM_value;
        top->PCPlus4W = PCPlus4W_value;
        top->ResultSrcW = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void ALUResultMWB() {
        initializeInputs();
        top->ResultSrcW = 0b00;
        evaluate();
        EXPECT_EQ(top->ResultW, ALUResultM_value);
    }

    void ReadDataWWB() {
        initializeInputs();
        top->ResultSrcW = 0b01;
        evaluate();
        EXPECT_EQ(top->ResultW, ReadDataW_value);
    }

    void PCPlus4WWB(){
        initializeInputs();
        top->ResultSrcW = 0b10;
        evaluate();
        EXPECT_EQ(top->ResultW, PCPlus4W_value);
    }

    void InvalidResultSrcWWB(){
        initializeInputs();
        top->ResultSrcW = 0b11;
        evaluate();
        EXPECT_EQ(top->ResultW, 0);
    }

};


