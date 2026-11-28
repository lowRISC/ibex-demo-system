# Smart Artix (XC7A50T) port

- `util/make_windows_pkg.sh [OUT]` generates the Windows package (firmware, FuseSoC-generated
  Vivado scripts, `build_ibex.bat`, `build_fw.bat`). It needs `fusesoc` and a RISC-V GCC on PATH.
- Copy the output to Windows (path without spaces), run `build_fw.bat` (optional, after editing
  `fw\app\main.c`), then `build_ibex.bat` with Vivado 2018.3.
- Full walkthrough (Chinese): [IBEX_SMART_ARTIX_GUIDE.html](IBEX_SMART_ARTIX_GUIDE.html)
