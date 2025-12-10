#include <cstdlib>
#include <utility>

#include "cpu_testbench.h"

unsigned int ticks = 0;

#define CYCLES 10000

TEST_F(CpuTestbench, TestLbuSb)
{
    setupTest("3_lbu_sb");
    initSimulation();
    runSimulation(CYCLES);
    EXPECT_EQ(getA0(), 300);
}

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    auto res = RUN_ALL_TESTS();
    return res;
}
