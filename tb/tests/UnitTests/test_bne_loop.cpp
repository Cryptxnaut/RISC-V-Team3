#include <cstdlib>
#include <utility>

#include "cpu_testbench.h"

#define CYCLES 100

TEST_F(CpuTestbench, TestBneLoop)
{
    setupTest("test_bne_loop");
    initSimulation();
    runSimulation(CYCLES);
    std::cout << "a0 value: " << top_->a0 << " (expected 10)" << std::endl;
    EXPECT_EQ(top_->a0, 10);
}

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    auto res = RUN_ALL_TESTS();
    return res;
}
