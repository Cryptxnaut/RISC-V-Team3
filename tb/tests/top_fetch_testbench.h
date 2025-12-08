#pragma once
#include "base_testbench.h"

class TopFetchTestbench : public BaseTestbench {
public:

    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;

        top->PCSrcE = 0;
        top->PCTargetE = 0;

        // Correct stall semantics:
        // Stall = 0 → allow update
        // Stall = 1 → freeze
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

    void clock() {
        top->clk = 0; evaluate();
        top->clk = 1; evaluate();
    }

    void simcycles(int n) {
        for(int i=0;i<n;i++) clock();
    }

    void async_reset() {
        top->rst = 1;
        evaluate();     // async reset immediately clears PC
        top->rst = 0;
    }

    // -------------------------------------------------------------------
    //                          TEST FUNCTIONS
    // -------------------------------------------------------------------

    void test_NormalPCIncrementAndPipelineCapture() {
        initializeInputs();
        async_reset();

        // Cycle 1 PC=0->4
        clock();
        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 4);

        // Cycle 2 PC=4->8
        clock();
        EXPECT_EQ(top->PCD, 4);
        EXPECT_EQ(top->PCPlus4D, 8);

        // Cycle 3 PC=8->12
        clock();
        EXPECT_EQ(top->PCD, 8);
        EXPECT_EQ(top->PCPlus4D, 12);
    }

    void test_InstructionMemoryReadCorrectness() {
        initializeInputs();
        async_reset();

        clock();
        uint32_t instr0 = top->InstrD;

        clock();
        uint32_t instr1 = top->InstrD;

        EXPECT_NE(instr0, 0u);
        EXPECT_NE(instr1, 0u);
        EXPECT_NE(instr0, instr1);
    }

    void test_BranchingBehaviour() {
        initializeInputs();
        async_reset();

        clock();  // PC = 0
        EXPECT_EQ(top->PCD, 0);

        // Branch to PC = 40
        top->PCSrcE = 1;
        top->PCTargetE = 40;
        clock();

        EXPECT_EQ(top->PCD, 40);
        EXPECT_EQ(top->PCPlus4D, 44);

        top->PCSrcE = 0;
        clock();
        EXPECT_EQ(top->PCD, 44);
    }

    void test_StallBehaviour() {
        initializeInputs();
        async_reset();

        // Normal cycle
        clock(); // PC=0->4
        EXPECT_EQ(top->PCD, 0);

        //
        // Stall Fetch: PC must FREEZE
        //
        top->StallF = 1; // stall = 1 → freeze PC

        uint32_t PC_hold = top->PCD;

        clock();
        EXPECT_EQ(top->PCD, PC_hold);  // no update

        //
        // Stall Decode: pipeline register must FREEZE
        //
        top->StallF = 0; // allow PC again
        top->StallD = 1; // freeze pipeline stage

        uint32_t Instr_hold = top->InstrD;
        clock();
        EXPECT_EQ(top->InstrD, Instr_hold);
    }

    void test_FlushPipelineRegister() {
        initializeInputs();
        async_reset();

        clock();
        uint32_t prevInstr = top->InstrD;

        top->FlushD = 1; // causes pipeline register to reset to bubble
        clock();

        EXPECT_EQ(top->InstrD, 32'h00000013); // bubble instruction
        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 0);

        top->FlushD = 0;
        clock();
        EXPECT_NE(top->InstrD, 32'h00000013);
    }

    void test_ResetOverride() {
        initializeInputs();
        clock(); // get some PC != 0

        EXPECT_NE(top->PCD, 0);

        top->rst = 1;
        evaluate(); // async reset
        EXPECT_EQ(top->PCD, 0);

        top->rst = 0;
        clock();
        EXPECT_EQ(top->PCD, 0);
        EXPECT_EQ(top->PCPlus4D, 4);
    }
};
