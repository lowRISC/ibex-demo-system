#!/usr/bin/env python3
"""Stand-in for: srec_cat X.bin -binary -offset 0 -byte-swap 4 -o X.vmem -vmem
Writes a 32-bit-word vmem file (word at byte offset 0 is written first)."""
import sys

def main(src, dst):
    data = open(src, "rb").read()
    data += b"\0" * (-len(data) % 4)
    with open(dst, "w") as f:
        f.write("@00000000\n")
        for i in range(0, len(data), 4):
            f.write("%08X\n" % int.from_bytes(data[i:i + 4], "little"))

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
