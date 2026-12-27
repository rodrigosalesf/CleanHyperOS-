@echo off
rem CleanHyperOS - Restauracao (Windows)
rem Chama o script PowerShell que reverte as alteracoes feitas na otimizacao.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0restore.ps1"
pause
