@echo off
setlocal enabledelayedexpansion
title CleanHyperOS - Otimizador Inteligente Xiaomi
cls

echo ======================================================================
echo                 CleanHyperOS - Inicializador Inteligente
echo ======================================================================
echo.
echo [INFO] Este inicializador APENAS verifica se Python e ADB ja existem
echo        no seu computador e, em seguida, roda run_clean_hyperos.py.
echo        Ele NAO baixa nem executa nenhum instalador silenciosamente.
echo        As unicas instalacoes possiveis sao feitas pela ferramenta
echo        oficial da Microsoft (winget), com o codigo do pacote na tela.
echo.

:: 1. Verificar se Python esta instalado
set "PY_CMD="
where python >nul 2>&1 && set "PY_CMD=python"
if not defined PY_CMD (
    where py >nul 2>&1 && set "PY_CMD=py"
)

if not defined PY_CMD (
    echo [!] Python 3 nao foi encontrado no seu computador.
    where winget >nul 2>&1
    if !ERRORLEVEL! equ 0 (
        echo [*] Instalando Python via winget (Windows Package Manager)...
        echo     Codigo do pacote: Python.Python.3.12
        winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements
        if !ERRORLEVEL! neq 0 (
            echo.
            echo [X] winget nao conseguiu instalar o Python automaticamente.
            echo     Instale manualmente (leva 1 minuto):
            echo       1. Abra https://www.python.org/downloads/
            echo       2. Baixe o instalador oficial e rode-o
            echo       3. MARQUE a opcao "Add python.exe to PATH"
            echo       4. Rode este arquivo (run.bat) novamente
            echo.
            pause
            exit /b 1
        )
    ) else (
        echo.
        echo [X] O winget nao esta disponivel neste Windows.
        echo     Instale o Python manualmente (leva 1 minuto):
        echo       1. Abra https://www.python.org/downloads/
        echo       2. Baixe o instalador oficial e rode-o
        echo       3. MARQUE a opcao "Add python.exe to PATH"
        echo       4. Rode este arquivo (run.bat) novamente
        echo.
        pause
        exit /b 1
    )

    :: Tentar localizar o Python recem-instalado
    for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do (
        if exist "%%D\python.exe" set "PY_CMD=%%D\python.exe"
    )
    if not defined PY_CMD (
        where python >nul 2>&1 && set "PY_CMD=python"
    )
    if not defined PY_CMD (
        echo.
        echo [X] Nao foi possivel detectar o Python recem-instalado nesta sessao.
        echo [*] Por favor, feche e abra novamente este arquivo (run.bat).
        echo.
        pause
        exit /b 1
    )
)

:: 2. Verificar se ADB esta instalado
where adb >nul 2>&1
if !ERRORLEVEL! neq 0 (
    if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" (
        set "PATH=%LOCALAPPDATA%\Android\Sdk\platform-tools;!PATH!"
    ) else (
        where winget >nul 2>&1
        if !ERRORLEVEL! equ 0 (
            echo [!] ADB (Android Debug Bridge) nao foi encontrado no sistema.
            echo [*] Instalando Google Platform Tools via winget...
            echo     Codigo do pacote: Google.PlatformTools
            winget install --id Google.PlatformTools -e --accept-source-agreements --accept-package-agreements
            if !ERRORLEVEL! neq 0 (
                echo [AVISO] winget nao conseguiu instalar o ADB.
            )
            :: Tentar localizar adb instalado pelo winget se ainda nao estiver no PATH atual
            for /d %%P in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\Google.PlatformTools*") do (
                if exist "%%P\platform-tools\adb.exe" set "PATH=%%P\platform-tools;!PATH!"
                if exist "%%P\adb.exe" set "PATH=%%P;!PATH!"
            )
        ) else (
            echo [AVISO] O gerenciador winget nao foi encontrado para instalar o ADB.
            echo         Baixe manualmente em https://developer.android.com/tools/releases/platform-tools
            echo         e adicione a pasta extraida ao PATH.
        )
    )
)

echo [OK] Ambiente pronto! Iniciando CleanHyperOS...
echo.
"%PY_CMD%" "%~dp0run_clean_hyperos.py" %*

pause
