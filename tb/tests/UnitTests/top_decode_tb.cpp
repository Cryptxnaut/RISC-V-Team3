#include "top_decode_testbench.h"

unsigned int ticks = 0;

/*
Integration test for top_decode.
Executes a predefined instruction sequence and validates:
- Register writeback correctness
- Immediate extension
- Control signal decode
- PC progression and branch behaviour
*/

TEST_F(TopDecodeTestbench, FullIntegrationProgram) {
    IntegrationProgram();
}
