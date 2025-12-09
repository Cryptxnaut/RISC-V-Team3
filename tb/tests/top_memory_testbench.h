#pragma once
#include "base_testbench.h"
#include <cstdint>

class TopMemoryTestbench : public BaseTestbench {
public:

    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;

        top->ALUResultM_M = 0;
        top->WriteDataM   = 0;
        top->RdM          = 0;
        top->PCPlus4M     = 0;

        top->RegWriteM    = 0;
        top->ResultSrcM   = 0;
        top->MemWriteM    = 0;

        evaluate();
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void clock() {
        top->clk = 0; evaluate();
        top->clk = 1; evaluate();
    }

    void async_reset() {
        top->rst = 1;
        evaluate();
        top->rst = 0;
        evaluate();
    }

    // ------------------------------------------------------------------
    // ORIGINAL TEST 1: Single write/read
    // ------------------------------------------------------------------
    void test_basic_write_read_single() {
        initializeInputs();
        async_reset();

        top->ALUResultM_M = 0x10;
        top->WriteDataM   = 0xABCD1234;
        top->MemWriteM    = 1;

        clock();                // write to memory
        top->MemWriteM = 0;

        clock();                // propagate ReadDataM → ReadDataW

        EXPECT_EQ(top->ReadDataW, (uint32_t)0xABCD1234);
    }

    // ------------------------------------------------------------------
    // ORIGINAL TEST 2: Passthrough pipeline behavior
    // ------------------------------------------------------------------
    void test_basic_passthrough_pipeline() {
        initializeInputs();
        async_reset();

        top->RegWriteM   = 1;
        top->ResultSrcM  = 2;
        top->ALUResultM_M = 0x11112222;
        top->RdM          = 7;
        top->PCPlus4M     = 0x200;

        clock();    // latch

        EXPECT_EQ(top->RegWriteW, 1);
        EXPECT_EQ(top->ResultSrcW, 2);
        EXPECT_EQ(top->ALUResultW, (uint32_t)0x11112222);
        EXPECT_EQ(top->RdW, 7);
        EXPECT_EQ(top->PCPlus4W, (uint32_t)0x200);
    }

    // ------------------------------------------------------------------
    // ORIGINAL TEST 3: Reset clears W-stage
    // ------------------------------------------------------------------
    void test_reset_clears_W_register() {
        initializeInputs();
        async_reset();

        top->RegWriteM   = 1;
        top->ResultSrcM  = 1;
        top->ALUResultM_M = 0xAAAA7777;
        top->RdM          = 9;
        top->PCPlus4M     = 0x400;

        clock();        // latch

        top->rst = 1;
        evaluate();

        EXPECT_EQ(top->RegWriteW, 0);
        EXPECT_EQ(top->ResultSrcW, 0);
        EXPECT_EQ(top->ALUResultW, 0);
        EXPECT_EQ(top->RdW, 0);
        EXPECT_EQ(top->PCPlus4W, 0);
        EXPECT_EQ(top->ReadDataW, 0);
    }

    // ------------------------------------------------------------------
    // NEW TEST: Basic write/read
    // ------------------------------------------------------------------
    void test_BasicMemoryWriteRead() {
        initializeInputs();
        async_reset();

        top->ALUResultM_M = 0x20;
        top->WriteDataM   = 0xCAFEBABE;
        top->MemWriteM    = 1;

        clock();        // write to memory
        top->MemWriteM = 0;

        clock();        // propagate read

        EXPECT_EQ(top->ReadDataW, (uint32_t)0xCAFEBABE);
    }

    // ------------------------------------------------------------------
    // NEW TEST: Multiple writes
    // ------------------------------------------------------------------
    void test_MultipleWritesDifferentAddresses() {
        initializeInputs();
        async_reset();

        // Write #1
        top->ALUResultM_M = 0x40;
        top->WriteDataM   = 0x11111111;
        top->MemWriteM = 1;
        clock();

        // Write #2
        top->ALUResultM_M = 0x44;
        top->WriteDataM   = 0x22222222;
        clock();

        top->MemWriteM = 0;

        // Read back both
        top->ALUResultM_M = 0x40;
        clock();
        EXPECT_EQ(top->ReadDataW, (uint32_t)0x11111111);

        top->ALUResultM_M = 0x44;
        clock();
        EXPECT_EQ(top->ReadDataW, (uint32_t)0x22222222);
    }

    // ------------------------------------------------------------------
    // NEW TEST: M_W register reset + passthrough
    // ------------------------------------------------------------------
    void test_MW_passthrough_and_reset() {
        initializeInputs();
        async_reset();

        top->RegWriteM   = 1;
        top->ResultSrcM  = 3;
        top->ALUResultM_M = 0x5555AAAA;
        top->RdM          = 12;
        top->PCPlus4M     = 0x300;

        clock();

        EXPECT_EQ(top->RegWriteW, 1);
        EXPECT_EQ(top->ResultSrcW, 3);
        EXPECT_EQ(top->ALUResultW, (uint32_t)0x5555AAAA);
        EXPECT_EQ(top->RdW, 12);
        EXPECT_EQ(top->PCPlus4W, (uint32_t)0x300);

        // Now reset
        top->rst = 1; evaluate();

        EXPECT_EQ(top->RegWriteW, 0);
    }

    // ------------------------------------------------------------------
    // NEW TEST: Address alignment
    // ------------------------------------------------------------------
    void test_AddressAlignmentAndBoundary() {
        initializeInputs();
        async_reset();

        // Misaligned 0x15
        top->ALUResultM_M = 0x15;
        top->WriteDataM   = 0x11223344;
        top->MemWriteM    = 1;

        clock();
        top->MemWriteM = 0;

        // Read aligned version 0x14
        top->ALUResultM_M = 0x14;

        clock();

        EXPECT_EQ(top->ReadDataW, (uint32_t)0x11223344);
    }

    // ------------------------------------------------------------------
    // NEW TEST: Read before write
    // ------------------------------------------------------------------
    void test_ReadBeforeWrite() {
        initializeInputs();
        async_reset();

        top->ALUResultM_M = 0x80;

        clock();

        EXPECT_EQ(top->ReadDataW, 0u);
    }

    // ------------------------------------------------------------------
    // NEW TEST: ResultSrc passthrough
    // ------------------------------------------------------------------
    void test_ResultSrc_passthrough() {
        initializeInputs();
        async_reset();

        top->ResultSrcM = 2;
        clock();

        EXPECT_EQ(top->ResultSrcW, 2);
    }
};
