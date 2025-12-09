#pragma once
#include "base_testbench.h"
#include <cstdint>
#include <cstdlib>
#include <ctime>

/*
 Integration tests for the Writeback stage (res_mux + passthroughs)
 - No clock required: module is purely combinational
*/

class TopWritebackTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        // inputs to DUT
        top->RegWriteW   = 0;
        top->ResultSrcW  = 0;
        top->ALUResultW  = 0;
        top->ReadDataW   = 0;
        top->PCPlus4W    = 0;
        top->RdW         = 0;

        // evaluate once to settle simulator
        evaluate();
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    // -------------------------
    // Tests
    // -------------------------

    // 1) ALU result selected (ResultSrcW = 00)
    void test_ALU_result_select() {
        initializeInputs();

        top->ALUResultW = 0x12345678;
        top->ResultSrcW = 0; // ALU
        top->RegWriteW = 1;
        top->RdW = 10;

        evaluate();

        EXPECT_EQ(top->ResultW, (uint32_t)0x12345678);
        EXPECT_EQ(top->RegWrite_out, (uint32_t)1);
        EXPECT_EQ(top->Rd_out, (uint32_t)10);
    }

    // 2) Load result selected (ResultSrcW = 01)
    void test_Load_result_select() {
        initializeInputs();

        top->ReadDataW = 0xDEADBEEF;
        top->ResultSrcW = 1; // Load
        evaluate();

        EXPECT_EQ(top->ResultW, (uint32_t)0xDEADBEEF);
    }

    // 3) PC+4 selection (ResultSrcW = 10)
    void test_PCPlus4_select() {
        initializeInputs();

        top->PCPlus4W = 0xCAFEBABE;
        top->ResultSrcW = 2; // PC+4
        evaluate();

        EXPECT_EQ(top->ResultW, (uint32_t)0xCAFEBABE);
    }

    // 4) Default/illegal case (ResultSrcW = 11) -> zero
    void test_Default_case_zero() {
        initializeInputs();

        top->ALUResultW = 0x11111111;
        top->ReadDataW  = 0x22222222;
        top->PCPlus4W   = 0x33333333;
        top->ResultSrcW = 3; // illegal/default
        evaluate();

        EXPECT_EQ(top->ResultW, (uint32_t)0x00000000);
    }

    // 5) RegWrite / Rd passthrough stability
    void test_RegWrite_Rd_passthrough() {
        initializeInputs();

        top->RegWriteW = 1;
        top->RdW = 7;
        evaluate();

        EXPECT_EQ(top->RegWrite_out, (uint32_t)1);
        EXPECT_EQ(top->Rd_out, (uint32_t)7);

        // flip them off
        top->RegWriteW = 0;
        top->RdW = 0;
        evaluate();
        EXPECT_EQ(top->RegWrite_out, (uint32_t)0);
        EXPECT_EQ(top->Rd_out, (uint32_t)0);
    }

    // 6) Stability: changing non-selected inputs must not change ResultW
    void test_Stability_of_unselected_inputs() {
        initializeInputs();

        // select ALU result and freeze it
        top->ALUResultW = 0xAAAA0001;
        top->ReadDataW  = 0xBBBB0002;
        top->PCPlus4W   = 0xCCCC0003;
        top->ResultSrcW = 0; // ALU
        evaluate();
        EXPECT_EQ(top->ResultW, (uint32_t)0xAAAA0001);

        // change others; ResultW must remain ALU
        top->ReadDataW = 0x11111111;
        top->PCPlus4W  = 0x22222222;
        evaluate();
        EXPECT_EQ(top->ResultW, (uint32_t)0xAAAA0001);

        // Now select ReadData, change ALU, ensure ResultW tracks ReadData only
        top->ResultSrcW = 1;
        top->ReadDataW = 0x55556666;
        evaluate();
        EXPECT_EQ(top->ResultW, (uint32_t)0x55556666);

        top->ALUResultW = 0x99999999;
        evaluate();
        EXPECT_EQ(top->ResultW, (uint32_t)0x55556666); // ALU change shouldn't matter now
    }

    // 7) Randomized stress test (golden model)
    void test_Randomized_selection_stress() {
        initializeInputs();
        std::srand(12345); // fixed seed for repeatability

        const int N = 200;
        for (int i = 0; i < N; ++i) {
            uint32_t a = (uint32_t)std::rand() << 16 ^ (uint32_t)std::rand();
            uint32_t b = (uint32_t)std::rand() << 16 ^ (uint32_t)std::rand();
            uint32_t c = (uint32_t)std::rand() << 16 ^ (uint32_t)std::rand();
            uint32_t sel = (uint32_t)(std::rand() % 4);

            top->ALUResultW = a;
            top->ReadDataW  = b;
            top->PCPlus4W   = c;
            top->ResultSrcW = sel;

            evaluate();

            uint32_t expected = 0;
            switch (sel) {
                case 0: expected = a; break;
                case 1: expected = b; break;
                case 2: expected = c; break;
                default: expected = 0; break;
            }
            ASSERT_EQ(top->ResultW, expected)
                << "Mismatch iteration " << i << " sel=" << sel
                << " a=0x" << std::hex << a
                << " b=0x" << std::hex << b
                << " c=0x" << std::hex << c << std::dec;
        }
    }
};
