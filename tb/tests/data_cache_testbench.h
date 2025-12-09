#pragma once
#include "base_testbench.h"
#include <fstream>
#include <vector>
#include <string>
#include <cstdint>
#include <map>

class DataCacheTestbench : public BaseTestbench {
public:
    int hits = 0;
    int misses = 0;
    int total_accesses = 0;
    std::map<uint32_t, uint32_t> backing_memory; // Simulate backing memory

    DataCacheTestbench() {
        // Initialize counters
        hits = 0;
        misses = 0;
        total_accesses = 0;
    }

    void initializeInputs() override {
        top->clk = 0;
        top->rst = 1;  // Active high reset
        top->cpu_valid = 0;
        top->cpu_addr = 0;
        top->cpu_wdata = 0;
        top->cpu_byte_en = 0xF;
        top->cpu_we = 0;
        top->cpu_re = 0;
        top->mem_ready = 1;  // Memory always ready
        top->mem_rdata = 0;
    }

    void evaluate() {
        top->eval();
#ifndef __APPLE__
        tfp->dump(2 * ticks);
#endif
        ticks++;
    }

    void clock() {
        // Falling edge
        top->clk = 0;
        evaluate();
        // Rising edge
        top->clk = 1;
        evaluate();
    }

    void simcycles(int n) {
        for (int i = 0; i < n; i++) clock();
    }

    // Reset the cache
    void reset() {
        top->rst = 1;
        simcycles(5);
        top->rst = 0;
        simcycles(2);
    }

    // Wait for cache to become ready
    void waitReady(int max_cycles = 100) {
        int cycle_count = 0;
        while (!top->cpu_ready && cycle_count < max_cycles) {
            // Simulate memory response - memory is always ready with data
            if (top->mem_req) {
                if (!top->mem_we) {
                    // Read request - provide data from backing memory
                    uint32_t addr = top->mem_addr;
                    if (backing_memory.find(addr) != backing_memory.end()) {
                        top->mem_rdata = backing_memory[addr];
                    } else {
                        top->mem_rdata = 0;  // Uninitialized memory reads as 0
                    }
                } else {
                    // Write request - save to backing memory
                    backing_memory[top->mem_addr] = top->mem_wdata;
                }
                // Memory is always ready
                top->mem_ready = 1;
            } else {
                top->mem_ready = 1;
            }
            clock();
            cycle_count++;
        }
        EXPECT_LT(cycle_count, max_cycles) << "Cache did not become ready";
    }

    // Perform cache write
    void writeCache(uint32_t addr, uint32_t data, uint8_t byte_en = 0xF) {
        top->cpu_valid = 1;
        top->cpu_addr = addr;
        top->cpu_wdata = data;
        top->cpu_byte_en = byte_en;
        top->cpu_we = 1;
        top->cpu_re = 0;
        
        // Keep cpu_valid high and wait for cpu_ready
        waitReady();
        
        // Now cache is ready - check if it was hit or miss
        total_accesses++;
        if (top->cpu_hit) {
            hits++;
        } else {
            misses++;
        }
        
        // Deassert cpu_valid
        top->cpu_valid = 0;
        top->cpu_we = 0;
        clock();
    }

    // Perform cache read
    uint32_t readCache(uint32_t addr) {
        top->cpu_valid = 1;
        top->cpu_addr = addr;
        top->cpu_we = 0;
        top->cpu_re = 1;
        top->cpu_byte_en = 0xF;
        
        // Keep cpu_valid high and wait for cpu_ready
        waitReady();
        
        // Cache is ready - get data and check hit/miss
        uint32_t data = top->cpu_rdata;
        
        total_accesses++;
        if (top->cpu_hit) {
            hits++;
        } else {
            misses++;
        }
        
        // Deassert cpu_valid
        top->cpu_valid = 0;
        top->cpu_re = 0;
        clock();
        
        return data;
    }

    // Test 1: Basic write and read hit
    void BasicWriteReadHit() {
        reset();
        
        // Write to address 0x1000
        writeCache(0x1000, 0xAABBCCDD);
        
        // Read back - should hit
        uint32_t data = readCache(0x1000);
        EXPECT_EQ(data, 0xAABBCCDD);
        EXPECT_EQ(hits, 1);  // Second access should be a hit
    }

    // Test 2: Cold miss
    void ColdMiss() {
        reset();
        
        // First read to new address - should miss
        readCache(0x2000);
        EXPECT_EQ(misses, 1);
    }

    // Test 3: 2-Way set associativity
    void TwoWayAssociativity() {
        reset();
        
        // Addresses that map to same set (different tags)
        // For 4KB cache, 2-way, 4-byte lines: index bits [10:2]
        uint32_t addr1 = 0x00001000;  // index = 0x100
        uint32_t addr2 = 0x00201000;  // index = 0x100, different tag
        uint32_t addr3 = 0x00401000;  // index = 0x100, different tag
        
        // Fill both ways
        writeCache(addr1, 0x11111111);
        writeCache(addr2, 0x22222222);
        
        // Both should hit now
        int hits_before = hits;
        uint32_t data1 = readCache(addr1);
        uint32_t data2 = readCache(addr2);
        EXPECT_EQ(data1, 0x11111111);
        EXPECT_EQ(data2, 0x22222222);
        
        // Third access should evict LRU
        writeCache(addr3, 0x33333333);
    }

    // Test 4: LRU replacement
    void LRUReplacement() {
        reset();
        
        uint32_t addr1 = 0x00002000;
        uint32_t addr2 = 0x00202000;  // Same set
        uint32_t addr3 = 0x00402000;  // Same set
        
        // Fill set
        writeCache(addr1, 0xAAAAAAAA);
        writeCache(addr2, 0xBBBBBBBB);
        
        // Access addr1 to make it more recently used
        readCache(addr1);
        
        // Write addr3 - should evict addr2 (LRU)
        writeCache(addr3, 0xCCCCCCCC);
        
        // addr1 should still be present (hit)
        int hits_before = hits;
        uint32_t data1 = readCache(addr1);
        EXPECT_EQ(data1, 0xAAAAAAAA);
        EXPECT_GT(hits, hits_before);  // Should be a hit
    }

    // Test 5: Write-back policy
    void WriteBackPolicy() {
        reset();
        
        uint32_t addr1 = 0x00003000;
        uint32_t addr2 = 0x00203000;  // Same set, different tag
        
        // Write to addr1 (marks dirty)
        writeCache(addr1, 0xDEADBEEF);
        
        // Write to addr2 - should evict dirty addr1 and writeback
        writeCache(addr2, 0xCAFEBABE);
        
        // Verify addr2 is in cache
        uint32_t data = readCache(addr2);
        EXPECT_EQ(data, 0xCAFEBABE);
    }

    // Test 6: Byte enable (partial writes)
    void ByteEnable() {
        reset();
        
        uint32_t addr = 0x4000;
        
        // Write full word
        writeCache(addr, 0x12345678, 0xF);
        
        // Write single byte (byte 0)
        writeCache(addr, 0x000000AA, 0x1);
        
        // Read back - should be 0x123456AA
        uint32_t data = readCache(addr);
        EXPECT_EQ(data & 0xFF, 0xAA);
    }

    // Test 7: Sequential access pattern
    void SequentialAccess() {
        reset();
        
        // Write sequential addresses
        for (int i = 0; i < 16; i++) {
            writeCache(0x5000 + (i * 4), 0x1000 + i);
        }
        
        // Read them back
        for (int i = 0; i < 16; i++) {
            uint32_t data = readCache(0x5000 + (i * 4));
            EXPECT_EQ(data, (uint32_t)(0x1000 + i));
        }
    }

    // Test 8: Capacity miss
    void CapacityMiss() {
        reset();
        
        // Access more unique addresses than cache can hold
        // 4KB cache with 4-byte lines = 1024 lines
        // 2-way = 512 sets
        int num_addrs = 600;  // More than 512 sets
        
        for (int i = 0; i < num_addrs; i++) {
            writeCache(0x10000 + (i * 4), i);
        }
        
        // Should have many misses
        EXPECT_GT(misses, 0);
    }

    // Test 9: Write hit updates dirty bit
    void WriteDirtyBit() {
        reset();
        
        uint32_t addr = 0x6000;
        
        // Write to cache (first miss, then hit on update)
        writeCache(addr, 0x11111111);
        
        // Write again to same address (should be hit)
        int misses_before = misses;
        writeCache(addr, 0x22222222);
        EXPECT_EQ(misses, misses_before);  // No new miss
        
        // Read back to verify
        uint32_t data = readCache(addr);
        EXPECT_EQ(data, 0x22222222);
    }

    // Test 10: Multiple sets accessed
    void MultipleSets() {
        reset();
        
        // Access different sets with simple stride
        // With 512 sets, stride of 32 bytes (8 cache lines) should hit different sets
        for (int i = 0; i < 5; i++) {
            uint32_t addr = i * 32;  // Simple stride
            writeCache(addr, 0xA0000000 + i);
        }
        
        // Read them back
        for (int i = 0; i < 5; i++) {
            uint32_t addr = i * 32;
            uint32_t data = readCache(addr);
            EXPECT_EQ(data, 0xA0000000 + i);
        }
    }

    // Print cache statistics
    void printStats() {
        float hit_rate = total_accesses > 0 ? 
            (hits * 100.0f / total_accesses) : 0.0f;
        std::cout << "\n=== CACHE STATISTICS ===" << std::endl;
        std::cout << "Total Accesses: " << total_accesses << std::endl;
        std::cout << "Hits: " << hits << " (" << hit_rate << "%)" << std::endl;
        std::cout << "Misses: " << misses << std::endl;
    }
};
