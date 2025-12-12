#pragma once
#include "base_testbench.h"

class FDRegTestbench : public BaseTestbench {
public:
    // Sample values
    int InstrF_value = 0x12345678;
    int PCF_value = 0x1000;
    int PCPlus4F_value = 0x1004;

    void initializeInputs() override {
        top->clk = 0;
        top->clr = 0;
        top->en = 1;  // enable by default
        top->InstrF = InstrF_value;
        top->PCF = PCF_value;
        top->PCPlus4F = PCPlus4F_value;
    }

    void clock() {
        // Rising edge triggers update
        top->clk = 0;
        evaluate();
        top->clk = 1;
        evaluate();
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    // Normal propagation when enabled
    void NormalRegTransferPGT() {
        initializeInputs();
        clock(); // 1 rising edge: values should propagate

        EXPECT_EQ(top->InstrD, InstrF_value);
        EXPECT_EQ(top->PCD, PCF_value);
        EXPECT_EQ(top->PCPlus4D, PCPlus4F_value);
    }

    // Clear active: outputs should reset
    void FlushClear() {
        initializeInputs();
        top->clr = 1;
        clock(); // rising edge with clear

        EXPECT_EQ(top->InstrD, 0x00000013); // per module default
        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 0);
    }

    // No update when enable is 0
    void NoUpdateWhenDisabled() {
        initializeInputs();
        top->en = 0; 
        clock();
        // Even if we change inputs, outputs stay same as before
        top->InstrF = 0xDEADBEEF;
        top->PCF = 0x2000;
        top->PCPlus4F = 0x2004;

        clock();


        //FIX
        EXPECT_EQ(top->InstrD, InstrF_value);
        EXPECT_EQ(top->PCD, PCF_value);
        EXPECT_EQ(top->PCPlus4D, PCPlus4F_value);
    }

    // Update after enable re-activated
    void SecondCycleEnable() {
        initializeInputs();
        top->en = 0;
        clock(); // first cycle: no update

        // Enable now
        top->en = 1;
        int InstrF_new = 0xCAFEBABE;
        int PCF_new = 0x3000;
        int PCPlus4F_new = 0x3004;

        top->InstrF = InstrF_new;
        top->PCF = PCF_new;
        top->PCPlus4F = PCPlus4F_new;

        clock(); // should propagate now

        EXPECT_EQ(top->InstrD, InstrF_new);
        EXPECT_EQ(top->PCD, PCF_new);
        EXPECT_EQ(top->PCPlus4D, PCPlus4F_new);
    }
};
