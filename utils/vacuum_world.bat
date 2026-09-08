@echo off
REM ======================================================
REM  vacuum_world.bat — VACUUM SQLite world databases
REM  Usage:  vacuum_world.bat [world_folder]
REM
REM  If no folder given, VACUUMs every world under
REM  %%APPDATA%%\Minetest\worlds\
REM ======================================================
setlocal enabledelayedexpansion

set WORLDS_DIR=%APPDATA%\Minetest\worlds
set SQLITE=sqlite3

if "%1" neq "" (
    call :vacuum_one "%~1"
    goto :eof
)

echo VACUUM-ing all worlds in %WORLDS_DIR% ...
echo.
for /d %%d in ("%WORLDS_DIR%\*") do (
    call :vacuum_one "%%d"
)
echo.
echo Done.
goto :eof

:vacuum_one
    set WORLD=%~1
    set DB=%WORLD%\map.sqlite

    if not exist "%DB%" (
        echo [SKIP] %WORLD% — no map.sqlite found
        goto :eof
    )

    echo [VACUUM] %WORLD%
    "%SQLITE%" "%DB%" "VACUUM;"
    if errorlevel 1 (
        echo [FAIL] sqlite3 returned error
    ) else (
        call :get_size "%DB%" SIZE
        echo [OK]   now %%SIZE%%
    )
    goto :eof

:get_size
    set %2=%~z1
    goto :eof
