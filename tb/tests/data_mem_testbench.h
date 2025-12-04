#pragma once
#include "base_testbench.h"

class DataMemTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        top->clk = 0;
        top->WE = 0;
        top->ALUResult = 0;
        top->WD = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void ALU_Addition() {
        initializeInputs();
        top->ALUop1 = 10;
        top->ALUop2 = 5;
        top-> ALUctrl = 0b000;
        evaluate();
        EXPECT_EQ(top->ALUout, 15);
        EXPECT_EQ(top->EQ, 0);
    }

    void ALU_Substraction() {
        initializeInputs();
        top->ALUop1 = 10;
        top->ALUop2 = 5;
        top-> ALUctrl = 0b001;
        evaluate();
        EXPECT_EQ(top->ALUout, 5);
        EXPECT_EQ(top->EQ, 0);
    }

    void ALU_ANDOROperations(){
        initializeInputs();
        top->ALUop1 = 0b1100;
        top->ALUop2 = 0b1010;
        top-> ALUctrl = 0b010;
        evaluate();
        EXPECT_EQ(top->ALUout, 0b1000);
        top->ALUctrl = 0b011;
        evaluate();
        EXPECT_EQ(top->ALUout, 0b1110);
    }

    void ALU_Comparison(){
        initializeInputs();
        top->ALUop1 = 5;
        top->ALUop2 = 10;
        top-> ALUctrl = 0b100;
        evaluate();
        EXPECT_EQ(top->ALUout, 1);
        top->ALUop1 = 10;
        top->ALUop2 = 5;
        evaluate();
        EXPECT_EQ(top->ALUout, 0);
    }

    void ALU_EQFlag(){
        initializeInputs();
        top->ALUop1 = 7;
        top->ALUop2 = 7;
        evaluate();
        EXPECT_EQ(top->EQ, 1);
        top->ALUop2 = 8;
        evaluate();
        EXPECT_EQ(top->EQ, 0);
    }
    
    void ALU_Default(){
        initializeInputs();
        top-> ALUctrl = 0b111;
        evaluate();
        EXPECT_EQ(top->ALUout, 0);
    }
};


