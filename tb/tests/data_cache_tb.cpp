#include "data_cache_testbench.h"

unsigned int ticks = 0;

TEST_F(DataCacheTestbench, BasicWriteReadHit) { 
    BasicWriteReadHit(); 
}

TEST_F(DataCacheTestbench, ColdMiss) { 
    ColdMiss(); 
}

TEST_F(DataCacheTestbench, TwoWayAssociativity) { 
    TwoWayAssociativity(); 
}

TEST_F(DataCacheTestbench, LRUReplacement) { 
    LRUReplacement(); 
}

TEST_F(DataCacheTestbench, WriteBackPolicy) { 
    WriteBackPolicy(); 
}

TEST_F(DataCacheTestbench, ByteEnable) { 
    ByteEnable(); 
}

TEST_F(DataCacheTestbench, SequentialAccess) { 
    SequentialAccess(); 
}

TEST_F(DataCacheTestbench, CapacityMiss) { 
    CapacityMiss(); 
}

TEST_F(DataCacheTestbench, WriteDirtyBit) { 
    WriteDirtyBit(); 
}

TEST_F(DataCacheTestbench, MultipleSets) { 
    MultipleSets(); 
}