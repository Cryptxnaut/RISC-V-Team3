#pragma once
#include "base_testbench.h"


class HazardUnitTestbench : public BaseTestbench {
public:

    //sample values generation for testing/garbage values
    int Rs1E_value = 0x553F00;
    int Rs2E_value = 0xDE20;
    int Rs1D_value = 0x451;
    int Rs2D_value = 0x451;
    int RdM_value = 0x4052F;
    int RdW_value = 0x981A;
    int RdE_value = 0x9521A;

    

    void initializeInputs() override {
        top->Rs1E = Rs1E_value;
        top->Rs2E = Rs2E_value;
        top->RdM = RdM_value;
        top->RdW = RdW_value;
        top->RegWriteM = 0;
        top->RegWriteW = 0;
        top->Rs1D = Rs1D_value;
        top->Rs2D = Rs2D_value;
        top->RdE = RdE_value;
        top->PCSrcE = 0;
        top->ResultSrcE_isLoad = 0;
    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void test_forwarding() {
    initializeInputs();

    // MEM -> EX forwarding
    top->Rs1E = RdM_value;  // Rs1E matches RdM
    top->RegWriteM = 1;
    evaluate();
    EXPECT_EQ(top->ForwardAE, 2); // Forward from MEM
    EXPECT_EQ(top->ForwardBE, 0); // Rs2E not matching

    // WB -> EX forwarding
    top->Rs2E = RdW_value;
    top->RegWriteW = 1;
    evaluate();
    EXPECT_EQ(top->ForwardBE, 1); // Forward from WB

    // No forwarding
    top->Rs1E = 0x12345;
    top->Rs2E = 0x67890;
    evaluate();
    EXPECT_EQ(top->ForwardAE, 0);
    EXPECT_EQ(top->ForwardBE, 0);
    }

    void test_load_use_stall() {
        initializeInputs();

        // EX stage has a load, ID uses the same register
        top->RdE = 0x1111;
        top->Rs1D = 0x1111;
        top->ResultSrcE_isLoad = 1;
        evaluate();
        EXPECT_EQ(top->StallF, 1);
        EXPECT_EQ(top->StallD, 1);
        EXPECT_EQ(top->FlushE, 1);

        // Load in EX, but ID uses different registers
        top->Rs1D = 0x2222;
        top->Rs2D = 0x3333;
        evaluate();
        EXPECT_EQ(top->StallF, 0);
        EXPECT_EQ(top->StallD, 0);
        EXPECT_EQ(top->FlushE, 0);
    }

    void test_branch_flush() {
        initializeInputs();

        // Branch taken
        top->PCSrcE = 1;
        evaluate();
        EXPECT_EQ(top->FlushD, 1);
        EXPECT_EQ(top->FlushE, 1);

        // Branch not taken
        top->PCSrcE = 0;
        evaluate();
        EXPECT_EQ(top->FlushD, 0);
        EXPECT_EQ(top->FlushE, 0);
    }



};


