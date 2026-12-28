#!/usr/bin/env python3
"""Turn the PT_NOTE of the .note.dusk.spare marker into PT_NULL, in place.

usage: elf_spare_phdr.py <elf64-le>
"""

import struct
import sys

PT_NOTE = 4

with open(sys.argv[1], "r+b") as f:
    data = f.read()
    if data[:4] != b"\x7fELF" or data[4] != 2 or data[5] != 1:
        sys.exit(f"{sys.argv[1]}: not a little-endian ELF64 image")
    phoff = struct.unpack_from("<Q", data, 0x20)[0]
    phentsize, phnum = struct.unpack_from("<HH", data, 0x36)
    for index in range(phnum):
        entry = phoff + index * phentsize
        p_type, _, p_offset = struct.unpack_from("<IIQ", data, entry)
        if p_type == PT_NOTE and data[p_offset + 12 : p_offset + 17] == b"DUSK\0":
            f.seek(entry)
            f.write(bytes(phentsize))
            sys.exit(0)
sys.exit(f"{sys.argv[1]}: no .note.dusk.spare program header")
