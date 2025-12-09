#pragma once
#include "base_testbench.h"
#include <cstdint>
#include <random>

// Integration tests for the Execute stage (ALU, forwarding, pc_target, E_M register)
class TopExecuteTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        // common
        top->clk = 0;
        top->rst = 0;

        // E-stage control/data inputs
        top->RegWriteE   = 0;
        top->ResultSrcE  = 0;
        top->MemWriteE   = 0;
        top->JumpE       = 0;
        top->BranchE     = 0;
        top->BranchIsNE_E= 0;
        top->ALUControlE = 0;
        top->ALUSrcE     = 0;

        top->RD1E        = 0;
        top->RD2E        = 0;
        top->PCE         = 0;
        top->Rs1E        = 0;
        top->Rs2E        = 0;
        top->RdE         = 0;
        top->ImmExtE     = 0;
        top->PCPlus4E    = 0;

        top->ForwardAE   = 0;
        top->ForwardBE   = 0;
        top->ResultW     = 0;
        top->ALUResultM_E= 0;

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

    // ============================================================
    // ORIGINAL TESTS 1–5
    // ============================================================

    // 1) ALU operations
    void test_ALU_operations() {
        initializeInputs();
        async_reset();

        struct ALUTest { int ctrl; int a; int b; int expected; };
        ALUTest tests[] = {
            {0b000, 10, 5, 15},        // add
            {0b001, 20,  3, 17},       // sub
            {0b010, 6, 3,  (6 & 3)},   // and
            {0b011, 6, 3,  (6 | 3)},   // or
            {0b100, -3, 2, 1}          // slt: -3 < 2 -> 1
        };

        for (auto &t : tests) {
            initializeInputs();
            async_reset();

            top->ALUControlE = t.ctrl;
            top->ALUSrcE = 0;
            top->RD1E = (uint32_t)t.a;
            top->RD2E = (uint32_t)t.b;
            top->RegWriteE = 1;
            top->PCPlus4E = 0x10;

            clock();
            EXPECT_EQ((int32_t) top->ALUResultM_M, t.expected);

            top->RegWriteE = 0;
            evaluate();
        }
    }

    // 2) ALUSrc immediate
    void test_ALUSrc_immediate() {
        initializeInputs();
        async_reset();

        top->ALUControlE = 0b000;
        top->ALUSrcE = 1;
        top->RD1E = 7;
        top->ImmExtE = 13;
        top->RegWriteE = 1;

        clock();
        EXPECT_EQ((int32_t)top->ALUResultM_M, 20);
    }

    // 3) Forwarding A/B
    void test_Forwarding() {
        initializeInputs();
        async_reset();

        // Forward A from W stage
        top->ForwardAE = 1;
        top->ForwardBE = 0;
        top->ResultW = 200;
        top->RD2E = 5;
        top->ALUControlE = 0b000;
        top->RegWriteE = 1;

        clock();
        EXPECT_EQ((int32_t)top->ALUResultM_M, 205);

        // Forward B from M stage
        initializeInputs();
        async_reset();

        top->ForwardAE = 0;
        top->ForwardBE = 2;
        top->RD1E = 7;
        top->ALUResultM_E = 555;
        top->ALUControlE = 0b000;
        top->RegWriteE = 1;

        clock();
        EXPECT_EQ((int32_t)top->ALUResultM_M, 562);
    }

    // 4) PC target, BEQ/BNE/JUMP logic
    void test_PCtarget_and_branch_logic() {
        initializeInputs();
        async_reset();

        top->PCE = 100;
        top->ImmExtE = 40;
        evaluate();
        EXPECT_EQ((int32_t)top->PCTargetE, 140);

        // BEQ
        initializeInputs();
        async_reset();
        top->RD1E = 77;
        top->RD2E = 77;
        top->ALUControlE = 0b001;
        top->BranchE = 1;
        top->BranchIsNE_E = 0;
        evaluate();
        EXPECT_TRUE(top->PCSrcE);

        // BNE
        initializeInputs();
        async_reset();
        top->RD1E = 7;
        top->RD2E = 9;
        top->ALUControlE = 0b001;
        top->BranchE = 1;
        top->BranchIsNE_E = 1;
        evaluate();
        EXPECT_TRUE(top->PCSrcE);

        // JUMP
        initializeInputs();
        async_reset();
        top->JumpE = 1;
        evaluate();
        EXPECT_TRUE(top->PCSrcE);
    }

    // 5) E→M register + async reset
    void test_EM_register_and_reset() {
        initializeInputs();
        async_reset();

        top->RegWriteE = 1;
        top->ResultSrcE = 2;
        top->MemWriteE = 1;
        top->RD1E = 11;
        top->RD2E = 22;
        top->ALUControlE = 0b000;
        top->ALUSrcE = 0;
        top->ImmExtE = 7;
        top->PCPlus4E = 0x100;
        top->RdE = 5;

        clock();

        EXPECT_EQ(top->RegWriteM, 1);
        EXPECT_EQ(top->ResultSrcM, 2);
        EXPECT_EQ(top->MemWriteM, 1);
        EXPECT_EQ(top->RdM, (uint32_t)5);
        EXPECT_EQ(top->PCPlus4M, (uint32_t)0x100);

        // async clear
        top->rst = 1;
        evaluate();

        EXPECT_EQ(top->RegWriteM, 0);
        EXPECT_EQ(top->ResultSrcM, 0);
        EXPECT_EQ(top->MemWriteM, 0);
        EXPECT_EQ(top->ALUResultM_M, 0);
        EXPECT_EQ(top->WriteDataM, 0);
        EXPECT_EQ(top->RdM, 0);
        EXPECT_EQ(top->PCPlus4M, 0);

        top->rst = 0;
        evaluate();
    }

    // ============================================================
    // NEW TESTS 6–10
    // ============================================================

    void test_ALU_boundary_values() {
        initializeInputs();
        async_reset();

        struct TV { int ctrl; uint32_t a; uint32_t b; int32_t exp; };
        TV vec[] = {
            {0b000, 0, 0, 0},
            {0b000, 0xFFFFFFFF, 1, 0},
            {0b001, 0, 1, -1},
            {0b100, 0xFFFFFFFF, 0, 1}
        };

        for (auto &t : vec) {
            initializeInputs();
            async_reset();

            top->ALUControlE = t.ctrl;
            top->RD1E = t.a;
            top->RD2E = t.b;
            top->RegWriteE = 1;

            clock();
            EXPECT_EQ((int32_t)top->ALUResultM_M, t.exp);
        }
    }

    void test_Forwarding_priority() {
        initializeInputs();
        async_reset();

        top->ForwardAE = 2;
        top->ForwardBE = 1;

        top->ALUResultM_E = 9999;
        top->ResultW = 1111;

        top->RD2E = 5;
        top->ALUControlE = 0b000;
        top->RegWriteE = 1;

        clock();
        EXPECT_EQ((int32_t)top->ALUResultM_M, 9999 + 1111);
    }

    void test_branch_corner_cases() {
        initializeInputs();
        async_reset();

        top->RD1E = 0x80000000;
        top->RD2E = 0;
        top->ALUControlE = 0b001;
        top->BranchE = 1;

        top->BranchIsNE_E = 0;
        evaluate();
        EXPECT_FALSE(top->PCSrcE);

        top->BranchIsNE_E = 1;
        evaluate();
        EXPECT_TRUE(top->PCSrcE);
    }

    void test_multi_cycle_forwarding_chain() {
        initializeInputs();
        async_reset();

        top->RD1E = 10;
        top->RD2E = 5;
        top->ALUControlE = 0b000;
        top->RegWriteE = 1;
        clock();
        uint32_t r1 = top->ALUResultM_M;

        initializeInputs();
        top->ALUResultM_E = r1;
        top->ForwardAE = 2;
        top->RD2E = 3;
        top->ALUControlE = 0b000;
        top->RegWriteE = 1;

        clock();
        EXPECT_EQ(top->ALUResultM_M, r1 + 3);
    }

    void test_EM_randomized_integrity() {
        std::mt19937 rng(12345);

        for (int i = 0; i < 20; i++) {
            initializeInputs();
            async_reset();

            uint32_t r1 = rng();
            uint32_t r2 = rng();
            uint32_t r3 = rng();

            top->RegWriteE = r1 & 1;
            top->ResultSrcE = r2 & 3;
            top->PCPlus4E = r3;
            top->RdE = (r1 >> 5) & 31;
            top->RD2E = r2;

            clock();

            EXPECT_EQ(top->RegWriteM, (r1 & 1));
            EXPECT_EQ(top->ResultSrcM, (r2 & 3));
            EXPECT_EQ(top->PCPlus4M, r3);
            EXPECT_EQ(top->RdM, (uint32_t)((r1 >> 5) & 31));
            EXPECT_EQ(top->WriteDataM, r2);
        }
    }
};
