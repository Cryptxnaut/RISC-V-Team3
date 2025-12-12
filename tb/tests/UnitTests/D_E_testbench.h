#pragma once
#include "base_testbench.h"


class DERegTestbench : public BaseTestbench {
public:

    //sample values generation for testing/garbage values
    int InstrD_value = 0x553F00;
    int PCPlus4D_value = 0xDE20;
    int RD1D_value = 0x451;
    int RD2D_value = 0x451;
    int Rs1D_value = 0x40;
    int Rs2D_value = 0x98;
    int RdD_value = 0x95;

    //careful w size of sample values!!


    

    void initializeInputs() override {
        top->clk = 0;
        top->clr = 0;
        top->InstrD = InstrD_value;
        top->PCPlus4D = PCPlus4D_value;
        top->RD1D = RD1D_value;
        top->RD2D = RD2D_value;
        top->Rs1D = Rs1D_value;
        top->Rs2D = Rs2D_value;
        top->RdD = RdD_value;
        top->RegWriteD = 1; //just a value
    }



    void clock() {
        // falling edget


        top->clk = 0;
        evaluate();

        // rising edge
        top->clk = 1;
        evaluate();
    }   


    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void NormalRegTransferPGT() {
        initializeInputs();
        clock();
        evaluate();
        EXPECT_EQ(top->InstrE, InstrD_value); 
        EXPECT_EQ(top->PCPlus4E, PCPlus4D_value); 
        EXPECT_EQ(top->RD1E, RD1D_value); 
        EXPECT_EQ(top->RD2E, RD2D_value);

        EXPECT_EQ(top->Rs1E, Rs1D_value); 
        EXPECT_EQ(top->Rs2E, Rs2D_value);  
        EXPECT_EQ(top->RdE, RdD_value);
        EXPECT_EQ(top->RegWriteE, 1);  
    }


    void FlushClear() {
        initializeInputs();
        top->clr=1;
        clock();
        EXPECT_EQ(top->InstrE, 0); 
        EXPECT_EQ(top->PCPlus4E, 0); 
        EXPECT_EQ(top->RD1E, 0); 
        EXPECT_EQ(top->RD2E, 0);
        EXPECT_EQ(top->Rs1E, 0); 
        EXPECT_EQ(top->Rs2E, 0);  
        EXPECT_EQ(top->RdE, 0);
        EXPECT_EQ(top->RegWriteE, 0);  
    }

    void NoUpdateWhenClear() {
        initializeInputs();
        top->clr = 1;
        clock();
        clock();
        clock();
        EXPECT_EQ(top->InstrE, 0); 
        EXPECT_EQ(top->PCPlus4E, 0); 
        EXPECT_EQ(top->RD1E, 0); 
        EXPECT_EQ(top->RD2E, 0);
        EXPECT_EQ(top->Rs1E, 0); 
        EXPECT_EQ(top->Rs2E, 0);  
        EXPECT_EQ(top->RdE, 0);
        EXPECT_EQ(top->RegWriteE, 0); 
    }

    void SecondCycleNoClear() {
        initializeInputs();
        top->clr = 1;
        clock();
        top->clr = 0;
        int InstrD_newval= 0x1234FFA0;
        top->InstrD = InstrD_newval;
        clock();
        EXPECT_EQ(top->InstrE, InstrD_newval); 
        EXPECT_EQ(top->PCPlus4E, PCPlus4D_value); 
        EXPECT_EQ(top->RD1E, RD1D_value); 
        EXPECT_EQ(top->RD2E, RD2D_value);
        EXPECT_EQ(top->Rs1E, Rs1D_value); 
        EXPECT_EQ(top->Rs2E, Rs2D_value);  
        EXPECT_EQ(top->RdE, RdD_value);
        EXPECT_EQ(top->RegWriteE, 1);
    }



};


