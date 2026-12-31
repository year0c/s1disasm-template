import glob, os, shutil

def convert(path):
    if os.path.exists(path + ".bak"):
        print(f"skip (already converted): {path}")
        return
    data = open(path, "rb").read()
    w = data[0] + 1
    h = data[1] + 1
    cells = data[2:]
    if len(cells) < w * h:
        print(f"WARNING {path}: {len(cells)} cells, header says {w}x{h}={w*h}; skipped")
        return
    if len(cells) > w * h:
        print(f"NOTE {path}: {len(cells)} cells, header covers {w*h}; extra bytes kept as cells")
    out = bytearray(data[:2])
    for b in cells:
        out.append(0x00)  # high byte of big-endian word
        out.append(b)     # original chunk ID
    shutil.copy(path, path + ".bak")
    open(path, "wb").write(out)
    print(f"converted {path}: {w}x{h}, {len(out)} bytes")

for p in sorted(glob.glob("levellayout/*.unc") + glob.glob("levellayoutbg/*.unc")):
    convert(p)
