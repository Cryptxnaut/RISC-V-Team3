#pragma once
#include "base_testbench.h"

class EMRegTestbench : public BaseTestbench {
public:
    // Sample values
    int RegWriteE_value = 1;
    int ResultSrcE_value = 2; 
    int MemWriteE_value = 1;
    int ALUResultE_value = 0x1234ABCD;
    int WriteDataE_value = 0x5678EF90;
    int RdE_value = 5;         
    int PCPlus4E_value = 0x1000;

    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;
        top->RegWriteE = RegWriteE_value;
        top->ResultSrcE = ResultSrcE_value;
        top->MemWriteE = MemWriteE_value;
        top->ALUResultE = ALUResultE_value;
        top->WriteDataE = WriteDataE_value;
        top->RdE = RdE_value;
        top->PCPlus4E = PCPlus4E_value;
    }

    void clock() {
    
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

    void NormalRegTransferPGT() {
        initializeInputs();
        clock();   
        EXPECT_EQ(top->RegWriteM, RegWriteE_value);
        EXPECT_EQ(top->ResultSrcM, ResultSrcE_value);
        EXPECT_EQ(top->MemWriteM, MemWriteE_value);
        EXPECT_EQ(top->ALUResultM, ALUResultE_value);
        EXPECT_EQ(top->WriteDataM, WriteDataE_value);
        EXPECT_EQ(top->RdM, RdE_value);
        EXPECT_EQ(top->PCPlus4M, PCPlus4E_value);
    }

    void FlushClear() {
        initializeInputs();
        top->rst = 1;
        clock(); 
        EXPECT_EQ(top->RegWriteM, 0);
        EXPECT_EQ(top->ResultSrcM, 0);
        EXPECT_EQ(top->MemWriteM, 0);
        EXPECT_EQ(top->ALUResultM, 0);
        EXPECT_EQ(top->WriteDataM, 0);
        EXPECT_EQ(top->RdM, 0);
        EXPECT_EQ(top->PCPlus4M, 0);
    }

    void SecondCycleNoClear() {
        initializeInputs();
        clock(); 
        top->RegWriteE = 0;
        top->ResultSrcE = 1;
        top->MemWriteE = 0;
        top->ALUResultE = 0xAAAA;
        top->WriteDataE = 0x5555;
        top->RdE = 3;
        top->PCPlus4E = 0x2000;
        clock(); // second clock: new values should propagate
        EXPECT_EQ(top->RegWriteM, 0);
        EXPECT_EQ(top->ResultSrcM, 1);
        EXPECT_EQ(top->MemWriteM, 0);
        EXPECT_EQ(top->ALUResultM, 0xAAAA);
        EXPECT_EQ(top->WriteDataM, 0x5555);
        EXPECT_EQ(top->RdM, 3);
        EXPECT_EQ(top->PCPlus4M, 0x2000);
    }
};
