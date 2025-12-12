#pragma once
#include "base_testbench.h"

class ProgramCounterTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;
        top->PCsrc = 0;
        top->ImmExt = 0;
        top->PC = 0;

    }

    // Evaluate the module and optionally dump waveform
    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    // Clock simulator - generates one clock cycle, analyzes PGT
    void clock() {
        // falling edge
        top->clk = 0;
        evaluate();

        // rising edge
        top->clk = 1;
        evaluate();
    }   


    // Multiple clock cycles
    void simcycles(int n) {
        for (int i = 0; i < n; i++) {
            clock();
        }
    }

    // Reset helper
    void reset() {
        top->rst = 1;
        evaluate();     // asynchronous reset works instantly
        top->rst = 0;
    }


    // Helper function to test one case
    void test_ResetAndCorrectIncOfPC() {
        // Initialize all inputs to known state
        initializeInputs();
        // clock_cycles(3) means: execute 3 clock cycles (of 4 bytes so PC = 12 at the end)
        simcycles(3);
        EXPECT_NE(top->PC, 0);
        EXPECT_EQ(top->PC, 12);  // Should be 12 after 3 cycles
        //Trigger reset on posedge clk
        top->rst = 1;
        clock();  // This creates: posedge clk with rst=1
        // Verify PC reset to 0 immediately
        EXPECT_EQ(top->PC, 0);
        // Step 5: Deassert reset and continue normal operation
        top->rst = 0;
        clock();  // Should continue from 0 → 4
        EXPECT_EQ(top->PC, 4);
    }

    void test_CorrectIncof4PC() {
        initializeInputs();
        for (int simcycle=0; simcycle<3; simcycle++){
            clock();
            int curr_expected_pc = (simcycle+1)*4;
            EXPECT_EQ(top->PC, curr_expected_pc);
        }
        clock();
        EXPECT_EQ(top->PC, 16);
    }

    void test_Branch_PCsourceBehaviour(){
        initializeInputs();
        top->ImmExt = 16;
        clock();
        EXPECT_EQ(top->PC, 4);
        top->PCsrc = 1; //toggle branching
        clock();
        EXPECT_EQ(top->PC, 20); //since 16 offset + 4 base adress
    }

    void test_PCSourceDynamicSwitch(){
        initializeInputs();
        top->ImmExt = 8;
        clock();
        EXPECT_EQ(top->PC, 4);
        top->PCsrc = 1; //toggle branching
        clock();
        EXPECT_EQ(top->PC, 12); //since 16 offset + 4 base adress
        top->PCsrc = 0;
        clock();
        EXPECT_EQ(top->PC, 16);
    }

    void test_resetOverride(){
        initializeInputs();
        clock();
        EXPECT_EQ(top->PC, 4);
        top->rst = 1;
        clock();
        EXPECT_EQ(top->PC, 0);
        top->rst = 0;
        clock();
        EXPECT_EQ(top->PC, 4);
    }
};


