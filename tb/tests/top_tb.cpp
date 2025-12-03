#include "top_testbench.h"

unsigned int ticks = 0;

/*
Verifies full functionality of reduced RISC V without memory block (no sw, lw)
Full integration, all in one go testing.
*/


TEST_F(TopTestbench, IntegrationTest){
    IntegrationProgram();
}