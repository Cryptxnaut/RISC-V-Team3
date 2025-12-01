#pragma once
#include "base_testbench.h"

class ProgramCounterTestbench : public BaseTestbench {
public:
    void initializeInputs() override {
        top->clk = 0;
        top->rst = 0;
        top->PCsrc = 0;
        top->ImmOp = 0;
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
    // dump variables into VCD file and toggle clock
        for (tick=0; tick<2; tick++) {
        // no trace needed . tfp->dump (2*simcyc+tick);
        top->clk = !top->clk;
        evaluate();
        }
    }

    // Multiple clock cycles
    void simcyles(int n) {
        for (int i = 0; i < n; i++) {
            clock();
        }
    }

    // Reset helper
    void reset() {
        top->rst = 1;
        clock();  // Apply reset for one clock cycle
        top->rst = 0;
    }

    // Helper function to test one case
    void test_ResetAndCorrectIncOfPC() {
        // Initialize all inputs to known state
        initializeInputs();
    
        // Step 2: Get PC to some non-zero value first
        top->PCsrc = 0;  // Sequential mode (PC+4)
        top->ImmOp = 0;
    
        // clock_cycles(3) means: execute 3 clock cycles (of 4 bytes so PC = 12 at the end)
        clock_cycles(3);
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


    void testResetAtPosedge() {
    initializeInputs();
    
    // Debug: Check initial state
    std::cout << "Initial PC: " << top->PC << std::endl;
    
    // Step 1: Try to advance PC
    top->PCsrc = 0;  // Sequential mode
    top->ImmOp = 0;
    
    std::cout << "Before first clock - PC: " << top->PC << std::endl;
    clock();
    std::cout << "After first clock - PC: " << top->PC << std::endl;
    
    // If PC is still 0, the issue is in the PC module
    if (top->PC == 0) {
        std::cout << "ERROR: PC not incrementing!" << std::endl;
        // Let's check what's happening inside
        std::cout << "PCsrc: " << (int)top->PCsrc << std::endl;
        std::cout << "ImmOp: " << top->ImmOp << std::endl;
        std::cout << "rst: " << (int)top->rst << std::endl;
        std::cout << "clk: " << (int)top->clk << std::endl;
    }
    
    // ... rest of test
    }
};


