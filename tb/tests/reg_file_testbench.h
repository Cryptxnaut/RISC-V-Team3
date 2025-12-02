#pragma once
#include "base_testbench.h"
#include <fstream>
#include <vector>
#include <string>
#include <cstdint>

class RegFileTestbench : public BaseTestbench {
public:

    std::vector<uint32_t> expectedRegs;

    // Load initial register values from reg_file.mem
    RegFileTestbench() {
        std::ifstream infile("../rtl/alu/reg_file.mem");
        std::string line;
        while (std::getline(infile, line)) {
            if (line.empty()) continue;
            uint32_t val = std::stoul(line, nullptr, 16);
            expectedRegs.push_back(val);
        }
        // pad to 32 registers if file is shorter
        while (expectedRegs.size() < 32)
            expectedRegs.push_back(0);
    }

    void initializeInputs() override {
        top->clk = 0;
        top->WE3 = 0;
        top->AD1 = 0;
        top->AD2 = 0;
        top->AD3 = 0;
        top->WD3 = 0;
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

    // Test writing to x1 and reading back
    void Writetox1() {
        initializeInputs();
        top->AD3 = 1;
        top->WD3 = 42;
        top->WE3 = 1;
        clock();  // write occurs on rising edge
        top->AD1 = 1;
        evaluate();  // read combinational outputs
        EXPECT_EQ(top->RD1, 42);
    }

    // Test that writing to x0 has no effect
    void AttemptWritetox0() {
        initializeInputs();
        top->AD3 = 0;
        top->WD3 = 99;
        top->WE3 = 1;
        clock();
        top->AD1 = 0;
        evaluate();
        EXPECT_EQ(top->RD1, 0);  // x0 must remain zero
    }

    // Test reading multiple addresses
    void ReadingMultipleAddresses() {
        initializeInputs();
        // Write some value first
        top->AD3 = 1;
        top->WD3 = 42;
        top->WE3 = 1;
        clock();

        top->AD1 = 1;
        top->AD2 = 10;
        evaluate();
        EXPECT_EQ(top->RD1, 42);
        EXPECT_EQ(top->RD2, expectedRegs[10]);
    }

    // Test writing to x10 and checking a0
    void Writetox10Checka0() {
        initializeInputs();
        top->AD3 = 10;
        top->WD3 = 123;
        top->WE3 = 1;
        clock();
        top->AD1 = 10;
        evaluate();
        EXPECT_EQ(top->a0, 123);
        EXPECT_EQ(top->RD1, 123);
    }

    // Optional: preload memory values check
    void CheckInitialRegs() {
        initializeInputs();
        for (int i = 0; i < 32; i++) {
            top->AD1 = i;
            evaluate();
            EXPECT_EQ(top->RD1, expectedRegs[i]);
        }
    }
};
