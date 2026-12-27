# =============================================================================
# CleanHyperOS - Script de Restauracao (Windows / PowerShell)
#
# Reverte TODAS as alteracoes feitas pelo run_clean_hyperos.py, usando o
# backup de pacotes gerado na execucao (pasta backup_hyperos/).
#
# Uso:
#   .\restore\restore.ps1        (ou dê duplo clique no restore.bat)
#
# Nao exige root. Usa os mesmos comandos ADB (pm enable / pm install-existing /
# settings put) que a ferramenta usa.
# =============================================================================
param(
    [string]$User = "0"
)

$ErrorActionPreference = "Continue"
$Dir = Split-Path -Parent $MyInvocation.MyCommand.Path

# Localiza a pasta de backup: ao lado do proprio script ou em ..\backup_hyperos
$SysList = Join-Path $Dir "all_system_packages.txt"
$DisList = Join-Path $Dir "currently_disabled_packages.txt"
if (-not (Test-Path $SysList)) {
    $Alt = Join-Path (Split-Path -Parent $Dir) "backup_hyperos"
    $SysList = Join-Path $Alt "all_system_packages.txt"
    $DisList = Join-Path $Alt "currently_disabled_packages.txt"
    $Dir = $Alt
}

if (-not (Test-Path $SysList) -or -not (Test-Path $DisList)) {
    Write-Host "ERRO: nao encontrei os arquivos de backup (all_system_packages.txt)."
    Write-Host "      Eles sao gerados na pasta backup_hyperos/ toda vez que o"
    Write-Host "      run_clean_hyperos.py roda. Se voce nunca rodou a ferramenta,"
    Write-Host "      nao ha nada a reverter."
    exit 1
}

function Invoke-Adb([string[]]$AdbArgs) {
    & adb @AdbArgs 2>&1 | ForEach-Object { "$_".Trim() }
}

$state = Invoke-Adb @("get-state")
if ("$state" -notmatch "device") {
    Write-Host "ERRO: nenhum dispositivo conectado/autorizado via ADB."
    Write-Host "      Confira a Depuracao USB e aprove a conexao no celular."
    exit 1
}

# Usuario alvo: le do target_user.txt (salvo pelo run_clean_hyperos.py)
# ou usa o padrao 0 (usuario principal). Aceita sobrescricao via parametro -User.
$RESTORE_USER = "0"
if ($PSBoundParameters.ContainsKey('User')) {
    $RESTORE_USER = $User
} elseif (Test-Path (Join-Path $Dir "target_user.txt")) {
    $FILE_USER = (Get-Content (Join-Path $Dir "target_user.txt") | Select-Object -First 1).Trim()
    if (-not [string]::IsNullOrWhiteSpace($FILE_USER)) {
        $RESTORE_USER = $FILE_USER
    }
}

Write-Host "======================================================================"
Write-Host "   CLEANHYPEROS - RESTAURACAO"
Write-Host "   Backup: $Dir"
Write-Host "   Usuario alvo: $RESTORE_USER"
Write-Host "======================================================================"

$nowDisabled = Invoke-Adb @("shell", "pm", "list", "packages", "-d")
$nowInstalled = Invoke-Adb @("shell", "pm", "list", "packages")
$wasDisabled = Get-Content $DisList | ForEach-Object { $_.Trim() }
$wasSystem = Get-Content $SysList | ForEach-Object { $_.Trim() }

$enabled = 0; $restored = 0; $failed = 0

foreach ($line in $wasSystem) {
    $pkg = $line -replace "^package:", ""
    if ([string]::IsNullOrWhiteSpace($pkg)) { continue }
    if ($wasDisabled -contains $line) { continue }

    if ($nowDisabled -contains $line) {
        $out = Invoke-Adb @("shell", "pm", "enable", "--user", $RESTORE_USER, $pkg)
        if ("$out" -match "enabled|Success") { Write-Host "  [REATIVADO]   $pkg"; $enabled++ }
        else { Write-Host "  [FALHA]       $pkg -> $out"; $failed++ }
    }
    elseif (-not ($nowInstalled -contains $line)) {
        $out = Invoke-Adb @("shell", "pm", "install-existing", "--user", $RESTORE_USER, $pkg)
        if ("$out" -match "Success") { Write-Host "  [REINSTALADO] $pkg"; $restored++ }
        else { Write-Host "  [FALHA]       $pkg -> $out"; $failed++ }
    }
}

Write-Host ""
Write-Host ">>> Restaurando configuracoes de sistema..."

Invoke-Adb @("shell", "settings", "put", "global", "private_dns_mode", "hostname") | Out-Null
Invoke-Adb @("shell", "settings", "put", "global", "private_dns_specifier", "") | Out-Null
Write-Host "  - DNS Privado restaurado (padrao do sistema)"

foreach ($k in @("window_animation_scale", "transition_animation_scale", "animator_duration_scale")) {
    Invoke-Adb @("shell", "settings", "put", "global", $k, "1.0") | Out-Null
}
Write-Host "  - Escala de animacoes restaurada para 1.0x"

$keys = @(
    @("global", "ad_id_enabled"), @("secure", "send_action_app_error"),
    @("global", "upload_apk_enable"), @("secure", "upload_apk_enable"),
    @("secure", "upload_log_pref"), @("secure", "upload_debug_log_pref"),
    @("secure", "upload_log_pref_last_status_for_passport"),
    @("global", "passport_ad_status"), @("global", "personalized_ad_enabled")
)
foreach ($k in $keys) { Invoke-Adb @("shell", "settings", "delete", $k[0], $k[1]) | Out-Null }
Invoke-Adb @("shell", "settings", "put", "global", "wifi_scan_always_enabled", "1") | Out-Null
Invoke-Adb @("shell", "settings", "put", "global", "ble_scan_always_enabled", "1") | Out-Null

foreach ($flag in @("adservice_enabled", "topics_kill_switch", "adid_kill_switch",
                    "cobalt_logging_enabled", "measurement_kill_switch", "fledge_select_ads_kill_switch")) {
    Invoke-Adb @("shell", "cmd", "device_config", "delete", "adservices", $flag) | Out-Null
}
Write-Host "  - Telemetria / Privacy Sandbox restaurados"

$socials = @("com.zhiliaoapp.musically", "com.twitter.android", "com.facebook.katana",
             "com.instagram.android", "com.instagram.barcelona", "com.spotify.music",
             "com.taxis99", "com.ubercab", "sinet.startup.inDriver")
foreach ($app in $socials) {
    foreach ($op in @("RUN_IN_BACKGROUND", "RUN_ANY_IN_BACKGROUND", "READ_CLIPBOARD",
                      "READ_CONTACTS", "COARSE_LOCATION", "FINE_LOCATION",
                      "ACTIVITY_RECOGNITION", "POST_NOTIFICATION")) {
        Invoke-Adb @("shell", "cmd", "appops", "set", $app, $op, "default") | Out-Null
    }
    Invoke-Adb @("shell", "am", "set-standby-bucket", $app, "active") | Out-Null
    Invoke-Adb @("shell", "dumpsys", "deviceidle", "whitelist", "+$app") | Out-Null
}
Write-Host "  - Isolamento de redes sociais / corridas removido"

Invoke-Adb @("shell", "pm", "grant", "com.android.chrome", "android.permission.POST_NOTIFICATIONS") | Out-Null
Invoke-Adb @("shell", "cmd", "appops", "set", "com.android.chrome", "POST_NOTIFICATION", "default") | Out-Null
Write-Host "  - Notificacoes do Chrome restauradas"

Invoke-Adb @("logcat", "-G", "256K") | Out-Null
Write-Host "  - Buffer de logcat restaurado para 256K"

Write-Host ""
Write-Host "======================================================================"
Write-Host "  RESTAURACAO CONCLUIDA: $enabled reativado(s), $restored reinstalado(s), $failed falha(s)."
Write-Host "  Reinicie o celular para garantir que tudo volte ao normal."
Write-Host "======================================================================"
