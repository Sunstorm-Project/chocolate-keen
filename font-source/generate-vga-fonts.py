"""Generate CP437 font tables from GNU Unifont 16.0.02 bitmap source."""
import gzip
import hashlib
from pathlib import Path
import sys

source = Path(sys.argv[1])
checksum = "b093c9d81275aafb5e1fc0e62624b0665b8165c8759609d1f23187c81288cdff"
if hashlib.sha256(source.read_bytes()).hexdigest() != checksum:
    raise SystemExit("Unexpected GNU Unifont input digest")
with gzip.open(source, "rt", encoding="ascii") as stream:
    glyphs = {int(code, 16): bytes.fromhex(rows)
              for code, rows in (line.strip().split(":") for line in stream)}

# DOS displays graphic symbols for these normally non-printable bytes.
graphics = " ☺☻♥♦♣♠•◘○◙♂♀♪♫☼►◄↕‼¶§▬↨↑↓→←∟↔▲▼"
assert len(graphics) == 32
codepoints = graphics + bytes(range(32, 127)).decode("ascii") + "⌂" + bytes(range(128, 256)).decode("cp437")
assert len(codepoints) == 256
print("/* Generated from GNU Unifont 16.0.02 under GPL-2.0-or-later. */")
print("#ifndef _CHOCOLATE_KEEN_VGA_FONTS_\n#define _CHOCOLATE_KEEN_VGA_FONTS_\n#include <stdint.h>")
for name, height in (("cga_8x8TextFont", 8), ("ega_8x14TextFont", 14), ("vga_8x16TextFont", 16)):
    print(f"static const uint8_t {name}[{256 * height * 8}] = {{")
    for character in codepoints:
        rows = glyphs[ord(character)]
        if len(rows) == 32:
            rows = bytes(sum(bool(int.from_bytes(rows[start:start + 2], "big") & (0xc000 >> (2 * col))) << (7 - col)
                             for col in range(8)) for start in range(0, 32, 2))
        assert len(rows) == 16
        # OR adjacent source rows so thin line art survives height reduction.
        output = []
        for row in range(height):
            start, end = row * 16 // height, (row + 1) * 16 // height
            pixels = rows[start]
            for extra in rows[start + 1:end]:
                pixels |= extra
            output.append(pixels)
        for pixels in output:
            print("    " + ", ".join(str((pixels >> bit) & 1) for bit in range(7, -1, -1)) + ",")
    print("};")
print("#endif")
