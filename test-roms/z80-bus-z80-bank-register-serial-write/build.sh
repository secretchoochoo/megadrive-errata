#!/bin/sh
# SPDX-License-Identifier: MIT
# Build the test ROM into build/rom.bin with GNU binutils for m68k.
# The output does not depend on the time or the build directory, so two
# builds with the same binutils version give the same SHA-256.
set -eu
cd "$(dirname "$0")"

AS=${AS:-m68k-elf-as}
LD=${LD:-m68k-elf-ld}
OBJCOPY=${OBJCOPY:-m68k-elf-objcopy}
SIZE=1081344         # $108000, must match ROM_END + 1 in main.s
CHECKSUM_AT=398      # header checksum word, $18E

mkdir -p build
"$AS" -m68000 -o build/main.o main.s
"$LD" -T link.ld -nostdlib --build-id=none -o build/rom.elf build/main.o
"$OBJCOPY" -O binary build/rom.elf build/rom.bin

size=$(wc -c < build/rom.bin | tr -d ' ')
if [ "$size" -ne "$SIZE" ]; then
    echo "build.sh: build/rom.bin is $size bytes, expected $SIZE" >&2
    exit 1
fi

# The header fields must sit at their fixed offsets (a short field would
# shift the region string, which .org 0x200 in main.s does not catch).
region=$(dd if=build/rom.bin bs=1 skip=496 count=3 2>/dev/null)
if [ "$region" != "JUE" ]; then
    echo "build.sh: header region field is not at \$1F0" >&2
    exit 1
fi

# Header checksum: 16-bit sum of the big-endian words from $200 to the end.
sum=$(od -An -v -tu1 -j 512 build/rom.bin | awk '
    { for (i = 1; i <= NF; i++) { if (n % 2 == 0) hi = $i; else s = (s + hi * 256 + $i) % 65536; n++ } }
    END { print s + 0 }')
hi=$((sum / 256))
lo=$((sum % 256))
printf "\\$(printf %03o "$hi")\\$(printf %03o "$lo")" |
    dd of=build/rom.bin bs=1 seek="$CHECKSUM_AT" conv=notrunc 2>/dev/null

if command -v sha256sum >/dev/null 2>&1; then
    sha256sum build/rom.bin
else
    shasum -a 256 build/rom.bin
fi
