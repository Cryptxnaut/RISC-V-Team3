#pragma once
#include "base_testbench.h"

class PCTest : public ::testing::Test {
protected:
    Vpc* dut;

    void SetUp() override {
        dut = new Vpc;
    }

    void TearDown() override {
        delete dut;
    }

    void reset() {
        dut->rst = 1;
        dut->clk = 0;
        dut->eval();
        dut->clk = 1;
        dut->eval();
        dut->rst = 0;
        dut->clk = 0;
        dut->eval();
    }

    void clock() {
        dut->clk = 0;
        dut->eval();
        dut->clk = 1;
        dut->eval();
    }
};

