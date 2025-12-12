#!/usr/bin/env python3
import sys

if len(sys.argv) != 3:
    print("Usage: pad_data.py <input_file> <output_file>")
    sys.exit(1)

input_file = sys.argv[1]
output_file = sys.argv[2]

# Write 65536 zeros (0x10000 bytes) to place data at correct offset  
with open(output_file, 'w') as out:
    for _ in range(65536):
        out.write('00\n')
    
    # Read gaussian data and convert from 16-bytes-per-line to 1-byte-per-line
    with open(input_file, 'r') as inp:
        for line in inp:
            # Split space-separated hex bytes
            bytes_in_line = line.strip().split()
            for byte in bytes_in_line:
                # Write each byte on its own line (pad to 2 chars if needed)
                out.write(f'{byte.rjust(2, "0")}\n')
