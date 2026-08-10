@echo off

setlocal EnableExtensions EnableDelayedExpansion
set "ITEMS_DELETED=0"

chcp 65001 >nul

echo.
echo ▓   ▓ ▓   ▓ ▓▓▓▓  ▓▓▓▓▓ ▓▓▓▓  ▓   ▓ ▓▓▓  ▓▓▓▓  ▓▓▓  ▓▓▓▓      ▓▓▓  ▓     ▓▓▓▓▓  ▓▓▓  ▓   ▓ ▓   ▓ ▓▓▓▓          
echo ▓░  ▓░ ▓ ▓ ░▓░░░▓ ▓░░░░░▓░░░▓ ▓░  ▓░ ▓░░▓ ░░░░▓ ░░▓ ▓░░░▓    ▓ ░░░ ▓░    ▓░░░░░▓ ░░▓ ▓▓  ▓░▓░  ▓░▓░░░▓
echo ▓▓▓▓▓░░ ▓ ░ ▓▓▓▓░░▓▓▓▓░░▓▓▓▓░░▓░░ ▓░░▓░░░▓▓▓░░▓░ ░▓░▓▓▓▓░░   ▓░ ░░░▓░░   ▓▓▓▓░░▓▓▓▓▓░▓░▓ ▓░▓░░ ▓░▓▓▓▓░░
echo ▓░░░▓░░ ▓░ ░▓░░░░ ▓░░░░ ▓░░▓░ ░▓░▓ ░░▓░░  ░░▓ ▓░░ ▓░▓░░▓░ ░  ▓░░   ▓░░   ▓░░░░ ▓░░░▓░▓░░▓▓░▓░░ ▓░▓░░░░ ░
echo ▓░░░▓░░ ▓░░ ▓░░░░░▓▓▓▓▓░▓░░░▓░  ▓ ░ ▓▓▓░▓▓▓▓░░ ▓▓▓ ░▓░░░▓░    ▓▓▓  ▓▓▓▓▓ ▓▓▓▓▓░▓░░░▓░▓░░ ▓░░▓▓▓ ░▓░░░░░
echo  ░░  ░░  ░░  ░░    ░░░░░ ░░  ░   ░ ░ ░░░ ░░░░ ░ ░░░ ░░░  ░     ░░░  ░░░░░ ░░░░░ ░░  ░░░░  ░░ ░░░ ░░░
echo   ░   ░   ░   ░     ░░░░░ ░   ░   ░   ░░░ ░░░░   ░░░  ░   ░     ░░░  ░░░░░ ░░░░░ ░   ░ ░   ░  ░░░  ░
echo.
echo WARNING: This script MUST be run from the GAME ROOT FOLDER.
echo Current Directory: "%~dp0"

set "ROOT=%~dp0"
set "FOUND_GAME_EXE=N"

for /r "%ROOT%" %%i in (*.exe) do (
    echo "%%~fi" | findstr /i /c:"\HV Backup\" >nul
    if errorlevel 1 (
        if %%~zi GEQ 125829120 (
            set "FOUND_GAME_EXE=Y"
            set "GAME_EXE_NAME=%%i"
        )
    )
)

if "%FOUND_GAME_EXE%"=="N" (
    echo [ERROR] No large game executable ^(^>^=120MB^) found in this folder or its subfolders.
    echo Cleanup operation aborted to prevent accidental changes in the wrong directory.
    pause
    exit /b
)

echo Verified: Found game executable "%GAME_EXE_NAME%".
echo This cleanup will target common Hypervisor/DenuvOwO files and related loaders.
echo.

echo Select platform:
echo    [1] Steam
echo    [2] EA
echo    [3] Ubisoft
echo    [4] All platforms
echo    [5] Common files only

set /p "PLATFORM=Enter choice (1-5): "
set "COMMON_FILES=winmm.dll version.dll dinput8.dll DenuvOwO.dll DenuvOwO.ini coldloader.dll coldloader.ini load.txt reflex.dll reflex.ini reflex_amd reflex_intel watchdog.exe DenuvOwO_AMD.bin DenuvOwO_INTEL.bin token_amd token_intel baselib.dll"
set "COMMON_FOLDERS=driver_amd driver_intel coldclient"
set "PLATFORM_FILES="
set "PLATFORM_FOLDERS="

if "%PLATFORM%"=="1" (
    set "PLATFORM_FILES=steamclient64.dll steamclient.dll steamclient_loader.exe ColdClientLoader.ini"
    set "PLATFORM_FOLDERS=steam_settings"
)

if "%PLATFORM%"=="2" (
    set "PLATFORM_FILES=preloader_l.dll anadius64.dll anadius.cfg dbdata.dll"
)

if "%PLATFORM%"=="3" (
    set "PLATFORM_FILES=dbdata.dll uplay_r264.dll upc_r2_loader64.dll uplay_r2_loader64.dll uplay_r2_loader64.ini upc_r2_loader64.ini upc_r2.ini"
)

if "%PLATFORM%"=="4" (
    set "PLATFORM_FILES=steamclient64.dll steamclient.dll steamclient_loader.exe ColdClientLoader.ini preloader_l.dll anadius64.dll anadius.cfg dbdata.dll uplay_r264.dll upc_r2_loader64.dll uplay_r2_loader64.dll uplay_r2_loader64.ini upc_r2_loader64.ini upc_r2.ini"
    set "PLATFORM_FOLDERS=steam_settings"
)

if not "%PLATFORM%"=="1" if not "%PLATFORM%"=="2" if not "%PLATFORM%"=="3" if not "%PLATFORM%"=="4" if not "%PLATFORM%"=="5" (
    echo Invalid platform selection.
    pause
    exit /b
)

set /p "CONFIRM=Are you sure you are in the correct folder? (Y/N): "
if /i "!CONFIRM!" neq "Y" (
    echo Operation cancelled by user.
    pause
    exit /b
)

set /p "CONFIRM2=This will DELETE HV related files (IT WON'T backup). ARE YOU ABSOLUTELY SURE? (Y/N): "
if /i "!CONFIRM2!" neq "Y" (
    echo Cleanup cancelled on second confirmation.
    pause
    exit /b
)

set "LIST_FILE=%TEMP%\hv_cleanup_list.txt"
if exist "%LIST_FILE%" del "%LIST_FILE%" >nul

echo.
echo Scanning for common files...
for %%f in (%COMMON_FILES%) do (
    for /r "%ROOT%" %%i in (%%f) do (
        echo "%%~fi" | findstr /i /c:"\HV Backup\" >nul
        if errorlevel 1 (
            if exist "%%~fi" echo %%~fi>> "%LIST_FILE%"
        )
    )
)

echo.
echo Scanning for common DenuvOwO tokens...
for /r "%ROOT%" %%i in (DenuvOwO_AMD*.bin) do (
    echo "%%~fi" | findstr /i /c:"\HV Backup\" >nul
    if errorlevel 1 (
        if exist "%%~fi" echo %%~fi>> "%LIST_FILE%"
    )
)

for /r "%ROOT%" %%i in (DenuvOwO_INTEL*.bin) do (
    echo "%%~fi" | findstr /i /c:"\HV Backup\" >nul
    if errorlevel 1 (
        if exist "%%~fi" echo %%~fi>> "%LIST_FILE%"
    )
)

if defined PLATFORM_FILES (
    echo.
    echo Scanning for platform specific files...
    for %%f in (!PLATFORM_FILES!) do (
        for /r "%ROOT%" %%i in (%%f) do (
            echo "%%~fi" | findstr /i /c:"\HV Backup\" >nul
            if errorlevel 1 (
                if exist "%%~fi" echo %%~fi>> "%LIST_FILE%"
            )
        )
    )
)

echo.
echo Scanning for common folders...
for %%d in (%COMMON_FOLDERS%) do (
    for /d /r "%ROOT%" %%i in (*) do (
        if /i "%%~nxi"=="%%d" (
            echo "%%~fi" | findstr /i /c:"\HV Backup\" >nul
            if errorlevel 1 (
                if exist "%%~fi\" echo %%~fi>> "%LIST_FILE%"
            )
        )
    )
)

if defined PLATFORM_FOLDERS (
    echo.
    echo Scanning for platform specific folders...
    for %%d in (!PLATFORM_FOLDERS!) do (
        for /d /r "%ROOT%" %%i in (*) do (
            if /i "%%~nxi"=="%%d" (
                echo "%%~fi" | findstr /i /c:"\HV Backup\" >nul
                if errorlevel 1 (
                    if exist "%%~fi\" echo %%~fi>> "%LIST_FILE%"
                )
            )
        )
    )
)

echo.
echo The following files/folders will be deleted:
echo ------------------------------------------
for /f "usebackq delims=" %%P in ("%LIST_FILE%") do (
    echo %%P
)
echo ------------------------------------------

set /p "CONFIRM_DELETE=Proceed with deletion? (Y/N): "
if /i "%CONFIRM_DELETE%" neq "Y" (
    echo Cleanup cancelled.
    del "%LIST_FILE%" >nul 2>&1
    pause
    exit /b
)

echo.
echo Starting deletion...
call :DeleteAll

echo.
echo Cleanup complete!
echo Items deleted: %ITEMS_DELETED%
echo (Now run Verify/Repair in your launcher to restore any original files.)
pause
exit /b

:DeleteAll
for /f "usebackq delims=" %%P in ("%LIST_FILE%") do (
    set "ITEM=%%P"
    if exist "!ITEM!" (
        echo [DELETING] "!ITEM!"
        rd /s /q "!ITEM!" 2>nul
        del /f /q "!ITEM!" 2>nul
        set /a ITEMS_DELETED+=1
    )
)
del "%LIST_FILE%" >nul 2>&1
exit /b