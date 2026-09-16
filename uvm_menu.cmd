@echo off
setlocal EnableDelayedExpansion

set TEST=smoke_test
set SEED=1

for /f "delims=" %%A in ('make -s get_settings_path') do set "SETT_PATH=%%A"

where xvlog >nul 2>&1
if errorlevel 1 (
    call %SETT_PATH%
rem C:\Xilinx\2025.1\Vivado\settings64.bat
)

:menu
cls

echo ============================================
echo                UVM RUNNER
echo ============================================
echo.
echo   Current Test : %TEST%
echo   Current Seed : %SEED%
echo.
echo   [S] Set Seed
echo   [T] Select Test
echo   [C] Compile
echo   [R] Run
echo   [W] Waveform
echo   [G] Config
echo   [Q] Quit
echo.
echo ============================================

choice /C STRCWGQ /N /M "Select option: "

if errorlevel 7 goto quit
if errorlevel 6 goto config
if errorlevel 5 goto waveform
if errorlevel 4 goto compile
if errorlevel 3 goto run
if errorlevel 2 goto test
if errorlevel 1 goto seed


:seed
cls
echo ============================================
echo                 SET SEED
echo ============================================
echo.

set /p SEED=Enter seed: 

goto menu


:test
cls
echo ============================================
echo               SELECT TEST
echo ============================================
echo.
echo   [1] smoke_test
echo   [2] coverage_test
echo   [3] sva_test
echo   [4] randomization_test
echo   [B] Back
echo.
echo ============================================

choice /C 1234B /N /M "Select test: "

if %errorlevel%==1 goto select_smoke
if %errorlevel%==2 goto select_coverage
if %errorlevel%==3 goto select_sva
if %errorlevel%==4 goto select_random
if %errorlevel%==5 goto menu

rem ============================================================
rem SELECT TEST
rem ============================================================

:select_smoke

set TEST=smoke_test
#set TEST_DIR=smoke_tests/test/smoke_test
#set TEST_PKG=smoke_tests/test/smoke_test/smoke_pkg.sv

goto menu


:select_coverage

set TEST=coverage_test
#set TEST_DIR=smoke_tests/test/coverage_test
#set TEST_PKG=smoke_tests/test/coverage_test/coverage_pkg.sv

goto menu


:select_sva

set TEST=sva_test
#set TEST_DIR=smoke_tests/test/sva_test
#set TEST_PKG=smoke_tests/test/sva_test/sva_pkg.sv

goto menu


:select_random

set TEST=randomization_test
#set TEST_NAME=fifo_test
#set TEST_DIR=smoke_tests/test/randomization_test
#set TEST_PKG=smoke_tests/test/randomization_test/fifo_pkg.sv

goto menu


:compile
cls
echo.
make compile
echo.
pause
goto menu


:run
cls
echo.
make run TEST=%TEST% SEED=%SEED%
echo.
pause
goto menu

:waveform
cls
echo.
make wave
echo.
pause
goto menu

:config
cls
@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "UI_Tools/config.ps1"
goto menu




:quit
exit /b