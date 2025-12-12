#!/usr/bin/env python3
import sys

# Read the gaussian data
with open('gaussian.mem', 'r') as f:
    lines = f.readlines()

bins = [0] * 256
iterations = 0
max_bin = 0
max_count = 0

for line in lines:
    bytes_in_line = line.strip().split()
    for byte_str in bytes_in_line:
        if byte_str:
            value = int(byte_str, 16)
            bins[value] += 1
            iterations += 1
            if bins[value] > max_count:
                max_count = bins[value]
                max_bin = value
            if bins[value] >= 200:
                print(f"Iteration {iterations}: bin[{value}] reached {bins[value]}")
                if bins[value] == 200:
                    print(f"FIRST bin to reach 200: bin[{value}]")
                    print(f"Total iterations at this point: {iterations}")
                    break
    else:
        continue
    break

print(f"\nFinal sum: {sum(bins)}")
print(f"All bins >= 200:")
for i, count in enumerate(bins):
    if count >= 200:
        print(f"  bin[{i}] = {count}")
