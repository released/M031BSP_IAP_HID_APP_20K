@echo off
setlocal ENABLEDELAYEDEXPANSION

REM ============================================================
REM                 [ Edit here only once ]
REM ============================================================
REM Input files (relative paths, as requested)
set "APP_HEX=.\obj\APROM_application.hex"
set "BOOT_HEX=..\..\IAP_HID\KEIL\obj\IAP_HID.hex"

REM srec_cat location (try local first, then PATH)
set "SREC_EXE=.\srec_cat.exe"

REM Address map (hex with 0x prefix, end is exclusive)
set "APP_START=0x00002800"
REM APP code last address
set "APP_END_EXCL=0x00007800"

REM CRC address location
set "CRC_ADDR=0x00007800"
REM CRC last address
set "CRC_END_EXCL=0x00007804"

REM Intel-HEX output block size
set "OUT_BLK=16"

REM ============================================================
REM           [ Derived paths - do not edit below ]
REM ============================================================
REM Folders inferred from inputs (since relative and fixed)
set "APP_DIR=.\obj"
set "BOOT_DIR=..\..\IAP_HID\KEIL\obj"

REM Outputs (placed under APP_DIR)
set "APP_HEX_BAK=%APP_DIR%\APROM_application_backup.hex"
set "APP_HEX_WITH_CRC=%APP_DIR%\APROM_application_CRC.hex"
set "APP_BIN_WITH_CRC=%APP_DIR%\APROM_application.bin"
REM set "MERGED_HEX=%APP_DIR%\boot_app.hex"
set "MERGED_HEX=.\boot_app.hex"
REM set "MERGED_BIN=%APP_DIR%\boot_app.bin"
set "MERGED_BIN=.\boot_app.bin"
REM set "CRC_LOG=%APP_DIR%\crc_log.txt"

REM ============================================================
REM                    Sanity checks
REM ============================================================
REM Ensure srec_cat is callable
if not exist "%SREC_EXE%" (
  where srec_cat >nul 2>&1
  if errorlevel 1 (
    echo [ERROR] srec_cat.exe not found. Put srec_cat.exe here or add to PATH.
    exit /b 1
  )
  set "SREC_EXE=srec_cat"
)

REM Ensure folders exist
if not exist "%APP_DIR%" mkdir "%APP_DIR%" >nul 2>&1
if not exist "%BOOT_DIR%" mkdir "%BOOT_DIR%" >nul 2>&1

REM Check input files
if not exist "%APP_HEX%" (
  echo [ERROR] APP hex not found: "%APP_HEX%"
  exit /b 2
)
if not exist "%BOOT_HEX%" (
  echo [ERROR] BOOT hex not found: "%BOOT_HEX%"
  exit /b 3
)

echo.
echo [1/7] Backup original APP hex
"%SREC_EXE%" "%APP_HEX%" -Intel ^
  -crop %APP_START% %APP_END_EXCL% ^
  -o "%APP_HEX_BAK%" -Intel
if errorlevel 1 exit /b 11

echo.
echo [2a/7] Generate APP_CRC.hex (append CRC at %CRC_ADDR%)
REM If you need to fill holes as 0xFF before CRC, insert the next line before -crc32:
REM   -fill 0xFF %APP_START% %CRC_ADDR%
"%SREC_EXE%" "%APP_HEX%" -Intel ^
  -crop %APP_START% %APP_END_EXCL% ^
  -fill 0xFF %APP_START% %APP_END_EXCL% ^
  -crc32-l-e %CRC_ADDR% ^
  -o "%APP_HEX_WITH_CRC%" -Intel
if errorlevel 1 exit /b 12

echo.
echo [2b/7] Print CRC to console (HEX_Dump)
REM output checksum
"%SREC_EXE%" "%APP_HEX%" -Intel ^
  -crop %APP_START% %APP_END_EXCL% ^
  -fill 0xFF %APP_START% %APP_END_EXCL% ^
  -crc32-l-e %CRC_ADDR% ^
  -crop %CRC_ADDR% %CRC_END_EXCL% ^
  -Output - -HEX_Dump
if errorlevel 1 exit /b 12


echo.
echo [3/7] Convert APP_CRC.hex to APP bin (0-based)
"%SREC_EXE%" "%APP_HEX_WITH_CRC%" -Intel ^
  -crop %APP_START% %CRC_END_EXCL% ^
  -offset -%APP_START% ^
  -o "%APP_BIN_WITH_CRC%" -binary
if errorlevel 1 exit /b 13

echo.
echo [4/7] Overwrite original APP hex with CRC version
"%SREC_EXE%" "%APP_HEX_WITH_CRC%" -Intel ^
  -crop %APP_START% %CRC_END_EXCL% ^
  -o "%APP_HEX%" -Intel
if errorlevel 1 exit /b 14

echo.
echo [5/7] Merge BOOT + APP (Intel HEX, %OUT_BLK%-byte records)
"%SREC_EXE%" "%BOOT_HEX%" -Intel ^
  "%APP_HEX%" -Intel ^
  -o "%MERGED_HEX%" -Intel -Output_Block_Size=%OUT_BLK%
if errorlevel 1 exit /b 15

echo.
echo [6/7] Convert merged HEX to BIN
"%SREC_EXE%" "%MERGED_HEX%" -Intel ^
  -crop 0x00000 %CRC_END_EXCL% ^
  -o "%MERGED_BIN%" -binary
if errorlevel 1 exit /b 16

echo.
echo [7/7] Done
echo APP backup  : "%APP_HEX_BAK%"
echo APP hex/CRC : "%APP_HEX%"
echo APP bin/CRC : "%APP_BIN_WITH_CRC%"
echo MERGED hex  : "%MERGED_HEX%"
echo MERGED bin  : "%MERGED_BIN%"
exit /b 0
