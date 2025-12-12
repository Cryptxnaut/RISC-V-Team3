#!/usr/bin/env python3
# Scan VCD for critical BNE exit conditions

import sys
import re

def main(vcd_file):
    # Parse VCD to build signal ID mappings
    signal_map = {}
    in_vars = False
    
    with open(vcd_file, 'r') as f:
        for line in f:
            line = line.strip()
            if line == '$var':
                in_vars = True
            elif line == '$enddefinitions':
                break
            elif in_vars and line.startswith('$var'):
                # Parse: $var wire 32 ! SrcAE [31:0] $end
                parts = line.split()
                if len(parts) >= 4:
                    sig_id = parts[3]
                    sig_name = parts[4] if len(parts) > 4 else ''
                    signal_map[sig_id] = sig_name
    
    # Now scan for values
    current_time = 0
    signals = {}
    found_first = False
    found_second = False
    first_cycle = 0
    
    with open(vcd_file, 'r') as f:
        for line in f:
            line = line.strip()
            
            # Timestamp
            if line.startswith('#'):
                current_time = int(line[1:])
                
                # Check condition at each timestamp
                srcA = signals.get('SrcAE', 0)
                srcB = signals.get('SrcBE', 0)
                branch = signals.get('BranchE', 0)
                zero = signals.get('ZeroE', 0)
                
                if branch == 1 and srcA == 200 and srcB == 200 and zero == 1:
                    if not found_first:
                        print(f"\n=== FIRST BNE EXIT (t1==200) ===")
                        print(f"Time: {current_time} (cycle ~{current_time//2})")
                        print(f"SrcAE: {srcA}")
                        print(f"SrcBE: {srcB}")
                        print(f"BranchE: {branch}")
                        print(f"ZeroE: {zero}")
                        print(f"PCSrcE: {signals.get('PCSrcE', '?')}")
                        print(f"PC_E: 0x{signals.get('PCE', 0):08x}")
                        found_first = True
                        first_cycle = current_time
                    elif not found_second:
                        print(f"\n=== SECOND BNE EXIT (t1==200) ===")
                        print(f"Time: {current_time} (cycle ~{current_time//2})")
                        print(f"Time difference from first: {current_time - first_cycle} ({(current_time - first_cycle)//2} cycles)")
                        print(f"SrcAE: {srcA}")
                        print(f"SrcBE: {srcB}")
                        found_second = True
                        break
                        
            # Binary value
            elif line.startswith('b'):
                parts = line.split()
                if len(parts) == 2:
                    value_str = parts[0][1:]  # Remove 'b'
                    sig_id = parts[1]
                    sig_name = signal_map.get(sig_id, sig_id)
                    
                    try:
                        value = int(value_str, 2)
                        signals[sig_name] = value
                    except:
                        pass
                        
            # Single bit value
            elif len(line) >= 2 and line[0] in '01xz':
                bit_val = 1 if line[0] == '1' else 0
                sig_id = line[1:]
                sig_name = signal_map.get(sig_id, sig_id)
                signals[sig_name] = bit_val

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 vcd_scan.py <waveform.vcd>")
        sys.exit(1)
    main(sys.argv[1])
