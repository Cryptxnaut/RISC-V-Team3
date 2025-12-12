#include <cstdlib>
#include "cpu_testbench.h"

#define CYCLES 10000

TEST_F(CpuTestbench, TestCount200)
{
    setupTest("test_count200");
    initSimulation();
    runSimulation(CYCLES);
    std::cout << "\n==== a0 = " << top_->a0 << " (expected 200) ====" << std::endl;
    EXPECT_EQ(top_->a0, 200);
}

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}
