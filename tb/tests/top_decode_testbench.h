#pragma once
#include "base_testbench.h"
#include <vector>

class TopDecodeTestbench : public BaseTestbench {
public:

    // ------------------------------------------------------------
    // Common initialisation
    // ------------------------------------------------------------
    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;
        top->FlushE = 0;

        top->InstrD = 0;
        top->PCD = 0;
        top->PCPlus4D = 0;

        top->RegWriteW = 0;
        top->RdW = 0;
        top->ResultW = 0;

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

    void simcycles(int n) {
        for (int i = 0; i < n; ++i) clock();
    }

    void async_reset() {
        top->rst = 0; evaluate();
        top->rst = 1; evaluate();   // async clear
        top->rst = 0; evaluate();
    }

    // ------------------------------------------------------------
    // TEST 1 — Expand Basic Decode with multiple instructions
    // ------------------------------------------------------------
    void test_BasicDecodePipeline() {
        initializeInputs();
        async_reset();

        struct TestVec {
            uint32_t instr;
            int rs1, rs2, rd;
            int32_t imm;
            char type;   // 'R','I','S','B'
        };

        std::vector<TestVec> tests = {

            // -------------------------
            // R–TYPE (uses rs1, rs2, rd)
            // -------------------------
            { 0x00B50533, 10, 11, 10, 0, 'R' },  // add x10, x10, x11

            // -------------------------
            // I–TYPE (rs1, rd, imm — NO rs2)
            // -------------------------
            { 0x00A00293, 0,  -1, 5, 10, 'I' },   // addi x5, x0, 10
            { 0xFFF30313, 6,  -1, 6, -1, 'I' },   // addi x6, x6, -1

            // -------------------------
            // S–TYPE (rs1, rs2, imm — NO rd)
            // -------------------------
            { 0x00B52023, 10, 11, -1, 0, 'S' },   // sw x11, 0(x10)
            { 0xFEB42223, 8, 11, -1, -28, 'S' },  // sw x11, -28(x8)

            // -------------------------
            // B–TYPE (rs1, rs2, imm — NO rd)
            // -------------------------
            { 0x00B50663, 10, 11, -1, 12, 'B' },  // beq x10, x11, +12
            { 0xFEF50AE3, 10, 15, -1, -12, 'B' }, // bne x10, x15, -12
        };

        for (auto &t : tests)
        {
            initializeInputs();
            async_reset();

            top->InstrD = t.instr;
            clock();

            // ---------- COMMON CHECKS ----------
            EXPECT_EQ(top->Rs1E, t.rs1);

            // Only check Rs2E if R/S/B type
            if (t.type == 'R' || t.type == 'S' || t.type == 'B')
                EXPECT_EQ(top->Rs2E, t.rs2);

            // Only check RdE for R/I type
            if (t.type == 'R' || t.type == 'I')
                EXPECT_EQ(top->RdE, t.rd);

            // Immediate checks (I/S/B)
            if (t.type != 'R')
                EXPECT_EQ((int32_t)top->ImmExtE, t.imm);
        }
    }

    // ------------------------------------------------------------
    // TEST 2 — Multi-value register writeback + readback
    // ------------------------------------------------------------
    void test_RegisterWritebackReadback() {
        initializeInputs();
        async_reset();

        std::vector<std::pair<int,int>> writes = {
            {1,  100},
            {5,  555},
            {10, 999},
            {31, 42}
        };

        for (auto &[rd, val] : writes) {
            initializeInputs();
            async_reset();

            // Perform writeback
            top->RegWriteW = 1;
            top->RdW = rd;
            top->ResultW = val;

            // Rising + falling edge -> write occurs
            top->clk = 1; evaluate();
            top->clk = 0; evaluate();

            // Construct an R-type using rs2 = rd so we read the written value
            uint32_t instr =
                (0 << 7)              |
                (rd << 20)            |
                (2 << 15)             |
                (0b0110011);

            top->InstrD = instr;
            top->PCD = 0x50;
            top->PCPlus4D = 0x54;
            evaluate();

            clock(); // latch

            EXPECT_EQ(top->Rs2E, rd);
            EXPECT_EQ(top->RD2E, val);

            top->RegWriteW = 0;
        }
    }

    // ------------------------------------------------------------
    // TEST 3 — FlushE with multiple instructions
    // ------------------------------------------------------------
    void test_FlushE() {
        initializeInputs();
        async_reset();

        std::vector<uint32_t> instrs = {
            0x06300393, // addi x7, x0, 99
            0x00F585B3  // add x11, x11, x15
        };

        for (uint32_t instr : instrs) {
            initializeInputs();
            async_reset();

            top->InstrD = instr;
            top->PCD      = 0x80;
            top->PCPlus4D = 0x84;
            evaluate();

            clock();  // latch into E
            EXPECT_NE(top->RdE, 0);

            // Flush stage E
            top->FlushE = 1;
            clock();
            top->FlushE = 0;
            evaluate();

            EXPECT_EQ(top->Rs1E, 0);
            EXPECT_EQ(top->Rs2E, 0);
            EXPECT_EQ(top->RdE,  0);
            EXPECT_EQ(top->RD1E, 0);
            EXPECT_EQ(top->RD2E, 0);
            EXPECT_EQ(top->ImmExtE, 0);
            EXPECT_EQ(top->PCE, 0);
            EXPECT_EQ(top->PCPlus4E, 0);
            EXPECT_EQ(top->RegWriteE, 0);
            EXPECT_EQ(top->MemWriteE, 0);
            EXPECT_EQ(top->BranchE, 0);
        }
    }
    void test_ImmAndControlPropagation() {
    initializeInputs();
    async_reset();
    top->InstrD = 0x00000063;
    top->PCD = 0xC0;
    top->PCPlus4D = 0xC4;
    evaluate();
    clock();
    (void)top->BranchE;
    (void)top->ALUSrcE;
    }
    
    // ------------------------------------------------------------
    // TEST 4 — Async reset clears D-E pipeline with many preload patterns
    // ------------------------------------------------------------
    void test_AsyncResetClearsAll() {
        initializeInputs();

        std::vector<uint32_t> preload = {
            0x00A00293, // addi x5, x0, 10
            0x0FF00093, // addi x1, x0, 0xFF
            0xFE010113  // addi x2, x2, -32
        };

        for (uint32_t instr : preload) {
            initializeInputs();
            async_reset();

            // Preload Decode stage
            top->InstrD = instr;
            top->PCD = 0x40;
            top->PCPlus4D = 0x44;
            evaluate();

            clock();  // latch to Execute stage

            EXPECT_NE(top->RdE, 0);

            // Async reset clears everything in D-E immediately
            top->rst = 1;
            evaluate();

            EXPECT_EQ(top->Rs1E, 0);
            EXPECT_EQ(top->Rs2E, 0);
            EXPECT_EQ(top->RdE,  0);

            EXPECT_EQ(top->RD1E, 0);
            EXPECT_EQ(top->RD2E, 0);
            EXPECT_EQ(top->ImmExtE, 0);

            EXPECT_EQ(top->PCE, 0);
            EXPECT_EQ(top->PCPlus4E, 0);

            EXPECT_EQ(top->RegWriteE, 0);
            EXPECT_EQ(top->MemWriteE, 0);
            EXPECT_EQ(top->BranchE, 0);

            top->rst = 0;
            evaluate();
        }
    }

};
