@echo off
setlocal EnableDelayedExpansion

:: ============================================================
:: docx2tex Portable - Self-contained DOCX to LaTeX converter
:: https://github.com/transpect/docx2tex
:: ============================================================
:: Usage: convert.bat myfile.docx [output_dir]

set "DOCX=%~dpnx1"
set "OUT_DIR=%~dpnx2"
set "SCRIPT_DIR=%~dp0"

if "%DOCX%"=="" (
    echo Usage: convert.bat myfile.docx [output_dir]
    echo.
    echo This script automatically:
    echo   1. Checks for Java JRE 17+ (downloads if missing)
    echo   2. Clones docx2tex with submodules if missing
    echo   3. Runs the conversion
    exit /b 1
)

:: ---- Step 1: Ensure Java ----
set "JRE_DIR=%SCRIPT_DIR%jre"
set "JAVA_EXE=%JRE_DIR%\bin\java.exe"

if not exist "%JAVA_EXE%" (
    echo [1/3] Java JRE not found. Downloading Eclipse Temurin 17...
    
    set "JRE_URL=https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jre/hotspot/normal/eclipse?project=jdk"
    set "JRE_ZIP=%TEMP%\jre17_portable.zip"
    
    powershell -Command "Invoke-WebRequest -Uri '!JRE_URL!' -OutFile '!JRE_ZIP!' -UseBasicParsing" 2>&1
    if errorlevel 1 (
        echo ERROR: Failed to download JRE. Please install Java 17+ manually.
        exit /b 1
    )
    
    powershell -Command "Expand-Archive -Path '!JRE_ZIP!' -DestinationPath '%JRE_DIR%' -Force"
    
    :: Find the actual java.exe (nested in versioned folder)
    for /d %%d in ("%JRE_DIR%\*") do (
        if exist "%%d\bin\java.exe" (
            set "JAVA_EXE=%%d\bin\java.exe"
        )
    )
    
    if not exist "%JAVA_EXE%" (
        echo ERROR: Java extraction failed.
        exit /b 1
    )
    echo        Java installed to %JAVA_EXE%
) else (
    echo [1/3] Java found at %JAVA_EXE%
)

:: ---- Step 2: Ensure docx2tex ----
set "D2T_DIR=%SCRIPT_DIR%docx2tex"
set "D2T_EXE=%D2T_DIR%\d2t.bat"

if not exist "%D2T_EXE%" (
    echo [2/3] docx2tex not found. Cloning from GitHub...
    git clone https://github.com/transpect/docx2tex "%D2T_DIR%" 2>&1
    if errorlevel 1 (
        echo ERROR: Failed to clone docx2tex. Please check git and network.
        exit /b 1
    )
    cd /d "%D2T_DIR%"
    git submodule update --init --recursive 2>&1
    cd /d "%SCRIPT_DIR%"
    echo        docx2tex installed.
) else (
    echo [2/3] docx2tex found at %D2T_DIR%
)

:: ---- Step 3: Copy docx and run ----
echo [3/3] Running conversion...
copy "%DOCX%" "%D2T_DIR%\" >nul
set "DOCX_NAME=%~nx1"

:: Set PATH to include bundled Java
set "JAVA_BIN=%~dp0jre\bin"
for /d %%d in ("%JRE_DIR%\*") do set "JAVA_BIN=%%d\bin"
set "PATH=%JAVA_BIN%;%PATH%"

cd /d "%D2T_DIR%"

if "%OUT_DIR%"=="" (
    call d2t.bat "%DOCX_NAME%"
) else (
    call d2t.bat "%DOCX_NAME%" "" "%OUT_DIR%"
)

cd /d "%SCRIPT_DIR%"

:: Show result
set "TEX_NAME=%~n1.tex"
if exist "%D2T_DIR%\%TEX_NAME%" (
    echo.
    echo ============================================
    echo  Conversion complete!
    echo  Output: %D2T_DIR%\%TEX_NAME%
    echo ============================================
) else (
    echo.
    echo WARNING: Conversion may have produced errors.
    echo Check log at %D2T_DIR%\%~n1.log
)

endlocal
