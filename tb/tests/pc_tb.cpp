#include "pc_testbench.h"

TEST_F(PCTest, ResetValue) {
    dut->rst = 1;
    dut->clk = 0;
    dut->eval();
    dut->clk = 1;
    dut->eval();
    dut->rst = 0;
    EXPECT_EQ(dut->PC, 0);
}

TEST_F(PCTest, IncrementBy4) {
    dut->rst = 1;
    dut->clk = 0;
    dut->eval();
    dut->clk = 1;
    dut->eval();
    dut->rst = 0;
    
    dut->PCsrc = 0;
    dut->ImmOp = 0;
    
    uint32_t expected_pc = 0;
    
    for (int i = 0; i < 5; i++) {
        EXPECT_EQ(dut->PC, expected_pc);
        dut->clk = 0;
        dut->eval();
        dut->clk = 1;
        dut->eval();
        expected_pc += 4;
    }
}

// ... similar for other tests

int main(int argc, char **argv) {
    Verilated::commandArgs(argc, argv);
    ::testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}