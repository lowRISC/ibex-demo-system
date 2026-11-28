#!/usr/bin/env bash
# Generate the self-contained Windows package for the Smart Artix build.
#
# Run on Linux from anywhere. Needs: fusesoc on PATH (or FUSESOC=...), a RISC-V GCC
# (riscv32-unknown-elf-* or riscv-none-elf-*) on PATH, python3.
#
#   util/make_windows_pkg.sh [OUT_DIR]        (default: <repo>/windows_pkg)
#
# Result (copy OUT_DIR to Windows, then run build_fw.bat / build_ibex.bat there):
#   OUT_DIR/build_ibex.bat, build_fw.bat      Vivado build / firmware build
#   OUT_DIR/fw/                               firmware sources (edit fw/app/main.c)
#   OUT_DIR/ibex-demo-system/build/...        FuseSoC-generated Vivado scripts + sources
#   OUT_DIR/ibex-demo-system/sw/c/build/...   program image (.vmem) read by synthesis
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${1:-$REPO/windows_pkg}"
FUSESOC="${FUSESOC:-fusesoc}"
NAME=smartartix_hello
IMG_REL=sw/c/build/demo/$NAME

# Pick whichever RISC-V GCC is available.
for P in riscv32-unknown-elf- riscv-none-elf-; do
  command -v "${P}gcc" >/dev/null 2>&1 && PREFIX="$P" && break
done
: "${PREFIX:?no RISC-V GCC found on PATH}"
# GCC >= 12 needs _zicsr for the CSR instructions.
ARCH=rv32imc
"${PREFIX}gcc" -march=rv32imc_zicsr -x c -c /dev/null -o /dev/null 2>/dev/null && ARCH=rv32imc_zicsr

echo "== 1/4 build firmware ($PREFIX, $ARCH)"
SW="$REPO/sw/c"
IMG="$REPO/$IMG_REL"
mkdir -p "$IMG"
"${PREFIX}gcc" -march=$ARCH -mabi=ilp32 -mcmodel=medany -Wall -O2 -fvisibility=hidden \
  -ffreestanding -nostartfiles -T "$REPO/sw/common/link.ld" -I "$SW/common" \
  "$SW/common/crt0.S" "$SW"/common/{demo_system,uart,timer,gpio,pwm,spi}.c \
  "$SW/demo/$NAME/main.c" -o "$IMG/$NAME.elf"
"${PREFIX}objcopy" -O binary "$IMG/$NAME.elf" "$IMG/$NAME.bin"
python3 "$REPO/util/bin2vmem.py" "$IMG/$NAME.bin" "$IMG/$NAME.vmem"

echo "== 2/4 generate Vivado scripts with FuseSoC"
rm -rf "$REPO/build"
# SRAMInitFile is resolved by Vivado relative to .../build/<core>/<target>/<core>.runs/synth_1
( cd "$REPO" && "$FUSESOC" --cores-root=. run --target=synth_smartartix --setup \
    lowrisc:ibex:demo_system --SRAMInitFile=../../../../../$IMG_REL/$NAME.vmem )

echo "== 3/4 assemble $OUT"
rm -rf "$OUT"
mkdir -p "$OUT/fw/app" "$OUT/fw/util" "$OUT/ibex-demo-system/$IMG_REL"
cp "$REPO"/util/smartartix/*.bat "$OUT/"
cp -r "$SW/common" "$OUT/fw/common" && rm -f "$OUT/fw/common/CMakeLists.txt"
cp "$REPO/sw/common/link.ld" "$OUT/fw/link.ld"
cp "$SW/demo/$NAME/main.c" "$OUT/fw/app/main.c"
cp "$REPO/util/bin2vmem.py" "$OUT/fw/util/"
cp -r "$REPO/build" "$OUT/ibex-demo-system/build"
cp "$IMG/$NAME.vmem" "$IMG/$NAME.bin" "$OUT/ibex-demo-system/$IMG_REL/"

echo "== 4/4 done"
du -sh "$OUT"
echo "Copy $OUT to Windows; there run build_fw.bat (optional) then build_ibex.bat."
