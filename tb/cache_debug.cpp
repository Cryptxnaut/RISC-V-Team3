#include <iostream>
#include <fstream>
#include <iomanip>

// Simple test to check if cache read-after-write works
int main() {
    std::ofstream outfile("cache_trace.txt");
    
    // Simulate the PDF loop behavior:
    // 1. Read bin[107] (address 0x16B = 0x100 + 107)
    // 2. Increment
    // 3. Write back
    // 4. Read again - should see updated value
    
    const int BIN_BASE = 0x100;
    const int BIN_INDEX = 107;
    const int BIN_ADDR = BIN_BASE + BIN_INDEX;
    
    outfile << "Testing cache read-after-write for bin[" << BIN_INDEX << "]" << std::endl;
    outfile << "Address: 0x" << std::hex << BIN_ADDR << std::dec << std::endl;
    outfile << std::endl;
    
    // Simulate what should happen:
    int bin_value = 0;
    
    for(int iteration = 1; iteration <= 220; iteration++) {
        // Read current value
        int read_value = bin_value;
        
        // Increment
        int new_value = read_value + 1;
        
        // Write back
        bin_value = new_value;
        
        if(iteration >= 195 || iteration <= 5) {
            outfile << "Iteration " << iteration << ": read=" << read_value 
                    << ", write=" << new_value << std::endl;
        }
        
        // Check termination condition
        if(new_value == 200) {
            outfile << std::endl << "TERMINATION at iteration " << iteration << std::endl;
            outfile << "bin[" << BIN_INDEX << "] = " << bin_value << std::endl;
            break;
        }
    }
    
    outfile << std::endl << "If hardware continues past 200, it means reads return stale data!" << std::endl;
    
    outfile.close();
    std::cout << "Debug trace written to cache_trace.txt" << std::endl;
    
    return 0;
}
