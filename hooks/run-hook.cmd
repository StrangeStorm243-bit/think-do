@echo off
REM Windows compatibility wrapper for hooks
set "SCRIPT_DIR=%~dp0"
bash "%SCRIPT_DIR%%~1" %2 %3 %4 %5 %6 %7 %8 %9
