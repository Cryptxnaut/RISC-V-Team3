#include <cstdlib>
#include <utility>

#include "cpu_testbench.h"

unsigned int ticks = 0;

#define CYCLES 10000

TEST_F(CpuTestbench, TestJalRet)
{
    setupTest("4_jal_ret");
    initSimulation();
    runSimulation(CYCLES);
    EXPECT_EQ(getA0(), 53);
}

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    auto res = RUN_ALL_TESTS();
    return res;
}
