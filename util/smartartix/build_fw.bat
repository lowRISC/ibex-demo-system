@echo off
REM Build the C firmware (fw\app\main.c) into the .vmem used by the Vivado project.
REM Needs: a RISC-V GCC on PATH (see GUIDE section 10) and Python 3 (py or python).
setlocal
set PREFIX=riscv-none-elf-
REM GCC 12+ (xPack) needs _zicsr; for old GCC 10 (lowRISC) use rv32imc
set ARCH=rv32imc_zicsr

set FW=%~dp0fw
set OUTDIR=%~dp0ibex-demo-system\sw\c\build\demo\smartartix_hello
set NAME=smartartix_hello
if not exist "%OUTDIR%" mkdir "%OUTDIR%"

%PREFIX%gcc --version >nul 2>&1 || (echo ERROR: %PREFIX%gcc not found on PATH & exit /b 1)

%PREFIX%gcc -march=%ARCH% -mabi=ilp32 -mcmodel=medany -Wall -O2 -fvisibility=hidden -ffreestanding ^
  -nostartfiles -T "%FW%\link.ld" -I "%FW%\common" ^
  "%FW%\common\crt0.S" "%FW%\common\demo_system.c" "%FW%\common\uart.c" "%FW%\common\timer.c" ^
  "%FW%\common\gpio.c" "%FW%\common\pwm.c" "%FW%\common\spi.c" "%FW%\app\main.c" ^
  -o "%OUTDIR%\%NAME%.elf" || exit /b 1

%PREFIX%objcopy -O binary "%OUTDIR%\%NAME%.elf" "%OUTDIR%\%NAME%.bin" || exit /b 1
%PREFIX%size "%OUTDIR%\%NAME%.elf"

where py >nul 2>&1 && (set PY=py) || (set PY=python)
%PY% "%FW%\util\bin2vmem.py" "%OUTDIR%\%NAME%.bin" "%OUTDIR%\%NAME%.vmem" || exit /b 1
echo OK: %OUTDIR%\%NAME%.vmem
echo Next: run build_ibex.bat to re-synthesize, then program the board.
