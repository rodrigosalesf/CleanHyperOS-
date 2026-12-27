@echo off
rem CleanHyperOS - Restauracao (Windows)
rem Chama o script PowerShell que reverte as alteracoes feitas na otimizacao.
rem Uso: restore.bat [usuario]   (ex: restore.bat 10  para Segundo Espaco)
if "%~1"=="" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0restore.ps1"
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0restore.ps1" -User %~1
)
pause
