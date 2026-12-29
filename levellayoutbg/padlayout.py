#!/usr/bin/env python3
"""Pads packed background layouts to 128x16 for GetBlockData.

Run from inside the layout folder:
    python3 padlayout.py              # dry run is the default
    python3 padlayout.py --apply      # write changes

Input : packed .unc files (byte 0 = width-1, byte 1 = height-1, then rows of width bytes)
Output: header (0x7F, 0x0F) followed by 16 rows of $100 bytes, each row holding
        128 chunk IDs. Columns repeat horizontally, matching the FG loader.
        Rows past the original height stay zero.
Originals are copied to <folder>_backup/ (a sibling folder) before overwriting.
"""
import os
import shutil
import sys

PAD_W = 0x80
PAD_H = 0x10
ROW_STRIDE = 0x100
HEADER = bytes([PAD_W - 1, PAD_H - 1])
PADDED_SIZE = 2 + PAD_H * ROW_STRIDE


def is_padded(data):
    return data[:2] == HEADER and len(data) in (PADDED_SIZE, PADDED_SIZE + 1)


def pad(data):
    w = data[0] + 1
    h = data[1] + 1
    if w > PAD_W or h > PAD_H:
        raise ValueError(f"layout {w}x{h} exceeds {PAD_W}x{PAD_H}")
    body = data[2:2 + w * h]
    if len(body) != w * h:
        raise ValueError("layout data is shorter than its header says")

    out = bytearray(HEADER)
    out += bytes(PAD_H * ROW_STRIDE)
    for r in range(h):
        row = body[r * w:(r + 1) * w]
        base = 2 + r * ROW_STRIDE
        for c in range(PAD_W):
            out[base + c] = row[c % w]
    return bytes(out)


def main():
    apply = "--apply" in sys.argv
    folder = os.path.abspath(".")
    backup = folder + "_backup"

    files = sorted(f for f in os.listdir(folder) if f.lower().endswith(".unc"))
    if not files:
        print(f"no .unc files found in {folder}")
        return

    print(f"folder: {folder}")
    print("mode  : " + ("APPLY" if apply else "dry run (add --apply to write)"))
    print()

    for name in files:
        path = os.path.join(folder, name)
        with open(path, "rb") as f:
            data = f.read()

        if is_padded(data):
            print(f"skip    {name} (already padded)")
            continue

        try:
            new = pad(data)
        except ValueError as e:
            print(f"ERROR   {name}: {e}")
            continue

        if not apply:
            print(f"would   {name}: {len(data)} -> {len(new)} bytes")
            continue

        os.makedirs(backup, exist_ok=True)
        shutil.copy2(path, os.path.join(backup, name))
        with open(path, "wb") as f:
            f.write(new)
        print(f"padded  {name}: {len(data)} -> {len(new)} bytes")


if __name__ == "__main__":
    main()
