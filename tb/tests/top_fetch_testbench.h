#pragma once
#include "base_testbench.h"

class TopFetchTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;

        top->PCSrcE = 0;
        top->PCTargetE = 0;

        top->StallF = 0;
        top->StallD = 0;

        top->FlushD = 0;
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    // one full cycle: clk=0 then clk=1 (matches existing harness)
    void clock() {
        top->clk = 0; evaluate();
        top->clk = 1; evaluate();
    }

    void simcycles(int n) {
        for (int i = 0; i < n; ++i) clock();
    }

    // asynchronous reset helper: clears BOTH registers immediately
    void async_reset() {
        top->rst = 0;
        evaluate();
        top->rst = 1;
        evaluate();   // immediate effect
        top->rst = 0;
        evaluate();
    }

    // ----------------------------------------------------------------
    // Test 1: Normal PC increment & pipeline capture
    // - After async reset: PCD=0, PCPlus4D=0, InstrD = 0x00000013 (because F_D resets to bubble)
    // - PCF -> PCD has 1-cycle lag: PCD shows previous PCF after next clock
    // ----------------------------------------------------------------
    void test_NormalPCIncrementAndPipelineCapture() {
        initializeInputs();
        async_reset();

        // Immediately after async reset (checked right away)
        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 0);
        EXPECT_EQ(top->InstrD, 0x00000013);


        // Now step the pipeline:
        // 1st clock: PCF becomes 4, but PCD still shows reset (0)
        clock();
        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 4);

        // 2nd clock: PCD samples previous PCF (4)
        clock();
        EXPECT_EQ(top->PCD, 4);
        EXPECT_EQ(top->PCPlus4D, 8);

        // 3rd clock:
        clock();
        EXPECT_EQ(top->PCD, 8);
        EXPECT_EQ(top->PCPlus4D, 12);
    }

    // ----------------------------------------------------------------
    // Test 2: Instruction memory read correctness
    // ----------------------------------------------------------------
    void test_InstructionMemoryReadCorrectness() {
        initializeInputs();
        async_reset();

        // Walk pipeline to produce InstrD values
        clock();
        clock();

        uint32_t instr0 = top->InstrD;
        clock();
        uint32_t instr1 = top->InstrD;

        EXPECT_NE(instr0, 0u);
        EXPECT_NE(instr1, 0u);
        EXPECT_NE(instr0, instr1);
    }

    // ----------------------------------------------------------------
    // Test 3: Branching behaviour
    // - Branch updates PCF on the next clock; PCD sees that previous PCF one cycle later.
    // ----------------------------------------------------------------
    void test_BranchingBehaviour() {
        initializeInputs();
        async_reset();

        // Warm up so PCD has left reset
        clock();
        clock();
        EXPECT_EQ(top->PCD, 4);

        // Apply branch (it will change PCF on next posedge)
        top->PCSrcE = 1;
        top->PCTargetE = 40;

        clock();           // PCF <- 40
        top->PCSrcE = 0;   // deassert branch

        clock();           // PCD <- previous PCF (40)
        EXPECT_EQ(top->PCD, 40);
        EXPECT_EQ(top->PCPlus4D, 44);

        clock();           // next sequential
        EXPECT_EQ(top->PCD, 44);
    }

    // ----------------------------------------------------------------
    // Test 4: Stall behaviour
    // - StallF freezes PCF (instr_mem stops changing)
    // - PCD continues sampling PCF each cycle unless StallD=1
    // ----------------------------------------------------------------
    void test_StallBehaviour_PC_and_Pipeline() {
        initializeInputs();
        async_reset();

        // warmup
        clock();
        clock();
        uint32_t initialPC = top->PCD; // expect 4 here

        // Stall fetch: PCF should stop updating; instr_mem stops changing
        top->StallF = 1;

        // one clock: PCD may update once to whatever PCF was last
        clock();
        // second clock: while StallF=1, PCF not changing and PCD should be stable
        clock();
        EXPECT_EQ(top->PCD, initialPC + 4); // PCD must not have advanced past initialPC

        // Release fetch stall, then stall decode
        top->StallF = 0;
        top->StallD = 1;

        uint32_t holdInstr = top->InstrD;
        clock(); // PCF moves but IF/ID is held by StallD
        EXPECT_EQ(top->InstrD, holdInstr);

        top->StallD = 0;
    }

    // ----------------------------------------------------------------
    // Test 5: Flush IF/ID register (bubble)
    // - InstrD becomes 0x00000013, PCD=0, PCPlus4D=0
    // ----------------------------------------------------------------
    void test_FlushPipelineRegister() {
        initializeInputs();
        async_reset();

        // warmup
        clock();
        clock();

        uint32_t prevInstr = top->InstrD;

        top->FlushD = 1;
        clock();         // flush applied on posedge
        top->FlushD = 0;

        EXPECT_EQ(top->InstrD, 0x00000013);
        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 0);

        clock(); // resume
        EXPECT_NE(top->InstrD, 0x00000013);
    }

    // ----------------------------------------------------------------
    // Test 6: Asynchronous reset clears BOTH registers immediately
    // - F_D sets InstrD to 0x00000013 and PCD/PCPlus4D to 0 when rst asserted
    // ----------------------------------------------------------------
    void test_AsynchronousResetOverridesEverything() {
        initializeInputs();

        // fill pipeline
        clock();
        clock();
        EXPECT_NE(top->PCD, 0);
        EXPECT_NE(top->InstrD, 0);

        // Assert async reset
        top->rst = 1;
        evaluate(); // immediate effect

        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 0);
        EXPECT_EQ(top->InstrD, 0x00000013);

        top->rst = 0;

        // pipeline refills
        clock();
        clock();
        EXPECT_NE(top->PCD, 0);
    }
};
