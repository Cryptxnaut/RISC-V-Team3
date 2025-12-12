#include <cstdlib>
#include <iostream>
#include "cpu_testbench.h"

#define CYCLES 10000

TEST_F(CpuTestbench, TestPdfDebug)
{
    setupTest("5_pdf");
    setData("reference/gaussian.mem");
    initSimulation();
    runSimulation(CYCLES * 100);
    
    std::cout << "\n====================" << std::endl;
    std::cout << "FINAL a0 VALUE: " << top_->a0 << " (0x" << std::hex << top_->a0 << std::dec << ")" << std::endl;
    std::cout << "====================" << std::endl;
    
    // Don't check, just print
}

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}
