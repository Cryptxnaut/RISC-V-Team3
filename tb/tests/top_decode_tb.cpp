#include "top_decode_testbench.h"

unsigned int ticks = 0;

/*
Integration tests for top.decode wiring and D_E register:
1) Basic decode -> D_E capture
2) Register writeback -> decode readback
3) FlushE clears D_E
4) Immediate/control wiring smoke tests
5) Async reset clears decode & pipeline registers
*/

TEST_F(TopDecodeTestbench, BasicDecodePipeline) {
    test_BasicDecodePipeline();
}

TEST_F(TopDecodeTestbench, RegisterWritebackAndReadback) {
    test_RegisterWritebackReadback();
}

TEST_F(TopDecodeTestbench, FlushEBehaviour) {
    test_FlushE();
}

TEST_F(TopDecodeTestbench, ImmAndControlPropagation) {
    test_ImmAndControlPropagation();
}

TEST_F(TopDecodeTestbench, AsyncResetClearsEverything) {
    test_AsyncResetClearsAll();
}
