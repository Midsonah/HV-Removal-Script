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

set "COMMON_FILES=winmm.dll version.dll dinput8.dll DenuvOwO.dll DenuvOwO.ini coldloader.dll coldloader.ini load.txt reflex.dll reflex.ini reflex_amd reflex_intel watchdog.exe token_amd token_intel baselib.dll"
set "COMMON_FOLDERS=driver_amd driver_intel coldclient"
set "STEAM_FILES=steamclient64.dll steamclient.dll steamclient_loader.exe ColdClientLoader.ini"
set "STEAM_FOLDERS=steam_settings"
set "EA_FILES=preloader_l.dll anadius64.dll anadius.cfg dbdata.dll"
set "UBI_FILES=dbdata.dll uplay_r264.dll upc_r2_loader64.dll uplay_r2_loader64.dll uplay_r2_loader64.ini upc_r2_loader64.ini upc_r2.ini"

set "ALL_CACHE=%TEMP%\hv_all_items.txt"
set "SCAN_PATTERNS=%TEMP%\hv_scan_patterns.txt"

echo Scanning game directory (single pass)...
(
    echo .exe
    echo .bin
    for %%f in (%COMMON_FILES% %COMMON_FOLDERS% %STEAM_FILES% %STEAM_FOLDERS% %EA_FILES% %UBI_FILES%) do @echo \%%f
) > "%SCAN_PATTERNS%"
dir /s /b /a "%ROOT%" 2>nul | findstr /i /l /e /g:"%SCAN_PATTERNS%" | findstr /i /v /l /c:"\\HV Backup\\" > "%ALL_CACHE%"

for /f "delims=" %%i in ('findstr /i /l /e /c:".exe" "%ALL_CACHE%"') do (
    if %%~zi GEQ 125829120 (
        set "FOUND_GAME_EXE=Y"
        set "GAME_EXE_NAME=%%i"
        goto :FoundExe
    )
)
:FoundExe
del "%SCAN_PATTERNS%" >nul 2>&1

if "%FOUND_GAME_EXE%"=="N" (
    echo [ERROR] No large game executable ^(^>^=120MB^) found in this folder or its subfolders.
    echo Cleanup operation aborted to prevent accidental changes in the wrong directory.
    del "%ALL_CACHE%" >nul 2>&1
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
set "PLATFORM_FILES="
set "PLATFORM_FOLDERS="

if "%PLATFORM%"=="1" (
    set "PLATFORM_FILES=%STEAM_FILES%"
    set "PLATFORM_FOLDERS=%STEAM_FOLDERS%"
)

if "%PLATFORM%"=="2" set "PLATFORM_FILES=%EA_FILES%"

if "%PLATFORM%"=="3" set "PLATFORM_FILES=%UBI_FILES%"

if "%PLATFORM%"=="4" (
    set "PLATFORM_FILES=%STEAM_FILES% %EA_FILES% %UBI_FILES%"
    set "PLATFORM_FOLDERS=%STEAM_FOLDERS%"
)

if not "%PLATFORM%"=="1" if not "%PLATFORM%"=="2" if not "%PLATFORM%"=="3" if not "%PLATFORM%"=="4" if not "%PLATFORM%"=="5" (
    echo Invalid platform selection.
    del "%ALL_CACHE%" >nul 2>&1
    pause
    exit /b
)

set /p "CONFIRM=Are you sure you are in the correct folder? (Y/N): "
if /i "!CONFIRM!" neq "Y" (
    echo Operation cancelled by user.
    del "%ALL_CACHE%" >nul 2>&1
    pause
    exit /b
)

set /p "CONFIRM2=This will DELETE HV related files (IT WON'T backup). ARE YOU ABSOLUTELY SURE? (Y/N): "
if /i "!CONFIRM2!" neq "Y" (
    echo Cleanup cancelled on second confirmation.
    del "%ALL_CACHE%" >nul 2>&1
    pause
    exit /b
)

set "LIST_FILE=%TEMP%\hv_cleanup_list.txt"
set "FILE_PATTERNS=%TEMP%\hv_file_patterns.txt"
set "FOLDER_PATTERNS=%TEMP%\hv_folder_patterns.txt"

del "%LIST_FILE%" "%FILE_PATTERNS%" "%FOLDER_PATTERNS%" >nul 2>&1

(for %%f in (%COMMON_FILES% %PLATFORM_FILES%) do @echo \%%f) > "%FILE_PATTERNS%"
(for %%d in (%COMMON_FOLDERS% %PLATFORM_FOLDERS%) do @echo \%%d) > "%FOLDER_PATTERNS%"

setlocal DisableDelayedExpansion
(
    for /f "delims=" %%P in ('findstr /i /l /e /g:"%FILE_PATTERNS%" "%ALL_CACHE%"') do @if not exist "%%P\" echo %%P
    for /f "delims=" %%P in ('findstr /i /r /c:"\\DenuvOwO_AMD[^\\]*\.bin$" /c:"\\DenuvOwO_INTEL[^\\]*\.bin$" "%ALL_CACHE%"') do @if not exist "%%P\" echo %%P
    for /f "delims=" %%P in ('findstr /i /l /e /g:"%FOLDER_PATTERNS%" "%ALL_CACHE%"') do @if exist "%%P\" echo %%P
) > "%LIST_FILE%"
endlocal

del "%FILE_PATTERNS%" "%FOLDER_PATTERNS%" "%ALL_CACHE%" >nul 2>&1

set "FOUND_ANY=N"
if exist "%LIST_FILE%" (
    for %%A in ("%LIST_FILE%") do if %%~zA GTR 0 set "FOUND_ANY=Y"
)

if "%FOUND_ANY%"=="N" (
    echo.
    echo No matching HV/DenuvOwO files or folders were found.
    del "%LIST_FILE%" >nul 2>&1
    pause
    exit /b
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
