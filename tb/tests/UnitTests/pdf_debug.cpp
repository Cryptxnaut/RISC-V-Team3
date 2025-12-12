#include "cpu_testbench.h"

// Quick test that runs just 50 cycles for GTKWave analysis
TEST_F(CpuTestbench, PdfDebug)
{
    setupTest("5_pdf");
    setData("reference/gaussian.mem");
    initSimulation();
    runSimulation(50);  // Just 50 cycles to keep VCD small
}

int main(int argc, char **argv)
{
    testing::InitGoogleTest(&argc, argv);
    return RUN_ALL_TESTS();
}
