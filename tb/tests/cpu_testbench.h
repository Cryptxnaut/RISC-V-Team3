#pragma once
#include "base_testbench.h"
#include <fstream>
#include <vector>
#include <string>
#include <cstdint>

class CpuTestbench : public BaseTestbench {
public:
    std::string test_dir;
    std::string data_file;

    CpuTestbench() {
        test_dir = "";
        data_file = "";
    }

    void initializeInputs() override {
        top->clk = 0;
        top->rst = 1;  // Active high reset for top_top
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void clock() {
        // Falling edge
        top->clk = 0;
        evaluate();
        // Rising edge
        top->clk = 1;
        evaluate();
    }

    void simcycles(int n) {
        for (int i = 0; i < n; i++) clock();
    }

    // Setup test by specifying test name (e.g., "1_addi_bne")
    void setupTest(const std::string& test_name) {
        test_dir = test_name;
    }

    // Set data file for tests that need data memory initialization
    void setData(const std::string& data_path) {
        data_file = data_path;
    }

    // Initialize the simulation - reset and load program
    void initSimulation() {
        initializeInputs();
        
        // Hold reset for a few cycles
        simcycles(5);
        
        // Release reset
        top->rst = 0;
        simcycles(2);
    }

    // Run simulation for specified number of cycles
    void runSimulation(int cycles) {
        for (int i = 0; i < cycles; i++) {
            clock();
        }
    }

    // Get the value of a0 register (output from top_top)
    uint32_t getA0() {
        return top->a0;
    }
};
