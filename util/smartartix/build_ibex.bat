@echo off
REM Run from this folder. Needs Vivado 2018.3 on PATH (or run "settings64.bat" first).
REM Builds the Ibex demo system for Smart Artix and writes the bitstream.
set PATH=C:\Xilinx\Vivado\2018.3\bin;%PATH%
cd /d "%~dp0ibex-demo-system\build\lowrisc_ibex_demo_system_0\synth_smartartix-vivado"
call vivado -notrace -mode batch -source lowrisc_ibex_demo_system_0.tcl || exit /b 1
call vivado -notrace -mode batch -source lowrisc_ibex_demo_system_0_synth.tcl lowrisc_ibex_demo_system_0.xpr || exit /b 1
call vivado -notrace -mode batch -source lowrisc_ibex_demo_system_0_run.tcl lowrisc_ibex_demo_system_0.xpr || exit /b 1
echo Bitstream: %cd%\lowrisc_ibex_demo_system_0.bit
