@echo off
setlocal EnableDelayedExpansion
title IA Portatil

set "SCRIPT_DIR=%~dp0"
set "BASE=%SCRIPT_DIR%"
if not exist "%BASE%bin\" (
    if exist "%SCRIPT_DIR%..\bin\" set "BASE=%SCRIPT_DIR%..\"
)

set "MODEL_DIR=%BASE%models"
if not exist "%MODEL_DIR%\" (
    if exist "%BASE%LMStudio\models\" set "MODEL_DIR=%BASE%LMStudio\models"
)

set "MOTOR="
set "NGL=999"

if /I "%~1"=="cpu" goto usar_cpu

if exist "%SystemRoot%\System32\nvcuda.dll" (
    if exist "%BASE%bin\cuda12\llama-server.exe" (
        set "MOTOR=%BASE%bin\cuda12"
        set "NGL=999"
        goto motor_listo
    )
)

if exist "%BASE%bin\vulkan\llama-server.exe" (
    set "MOTOR=%BASE%bin\vulkan"
    set "NGL=999"
    goto motor_listo
)

:usar_cpu
if exist "%BASE%bin\cpu\llama-server.exe" (
    set "MOTOR=%BASE%bin\cpu"
    set "NGL=0"
    goto motor_listo
)

echo [ERROR] No se encontro llama-server.exe en bin\cuda12, bin\vulkan ni bin\cpu.
pause
exit /b 1

:motor_listo
echo Raiz: %BASE%   Motor: %MOTOR%   (-ngl %NGL%)
echo [1] Qwen3-4B   [2] Gemma 4 26B (MoE)   [3] Salir
set /p "OP=Opcion: "

if "%OP%"=="3" exit /b 0

set "MODEL="
if "%OP%"=="1" (
    for /f "delims=" %%F in ('dir /b /s "%MODEL_DIR%\*qwen*.gguf" 2^>nul') do (
        if not defined MODEL set "MODEL=%%F"
    )
)
if "%OP%"=="2" (
    for /f "delims=" %%F in ('dir /b /s "%MODEL_DIR%\*gemma*.gguf" 2^>nul') do (
        if not defined MODEL set "MODEL=%%F"
    )
)

if not defined MODEL (
    echo [ERROR] Opcion invalida o no se encontro un archivo .gguf en:
    echo %MODEL_DIR%
    pause
    exit /b 1
)

echo.
echo Cargando: %MODEL%
echo Servidor API en: http://127.0.0.1:8080
echo.

set "PATH=%MOTOR%;%PATH%"
pushd "%MOTOR%"
llama-server.exe -m "%MODEL%" -c 8192 -ngl %NGL% --host 127.0.0.1 --port 8080
popd

echo.
echo El servidor se ha detenido.
pause
