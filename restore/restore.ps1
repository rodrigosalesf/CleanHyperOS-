# =============================================================================
# CleanHyperOS - Script de Restauracao (Windows / PowerShell)
#
# Reverte TODAS as alteracoes feitas pelo run_clean_hyperos.py, usando o
# backup de pacotes gerado na execucao (pasta backup_hyperos/).
#
# Uso:
#   .\restore\restore.ps1        (ou dê duplo clique no restore.bat)
#   .\restore\restore.ps1 -User 10   # sobrescreve o usuario alvo
#
# Nao exige root. Usa os mesmos comandos ADB (pm enable / pm install-existing /
# settings put) que a ferramenta usa.
# =============================================================================
param(
    [string]$User = "0"
)

$ErrorActionPreference = "Continue"
$Dir = Split-Path -Parent $MyInvocation.MyCommand.Path

# ---------------------------------------------------------
# Localiza a pasta de backup do dispositivo
# ---------------------------------------------------------
$SysList = Join-Path $Dir "all_system_packages.txt"
$DisList = Join-Path $Dir "currently_disabled_packages.txt"
$TxBackup = Join-Path $Dir "transactional_backup.json"

if (-not (Test-Path $SysList)) {
    # Procurar subpastas em backup_hyperos/ (backup vinculado ao dispositivo)
    $Candidates = @()
    if (Test-Path (Join-Path (Split-Path -Parent $Dir) "backup_hyperos")) {
        $Candidates = Get-ChildItem -Path (Join-Path (Split-Path -Parent $Dir) "backup_hyperos") -Directory |
            Where-Object { Test-Path (Join-Path $_.FullName "all_system_packages.txt") } |
            Sort-Object LastWriteTime -Descending
    }
    if ($Candidates.Count -gt 0) {
        $BackupDir = $Candidates[0].FullName
        $SysList = Join-Path $BackupDir "all_system_packages.txt"
        $DisList = Join-Path $BackupDir "currently_disabled_packages.txt"
        $TxBackup = Join-Path $BackupDir "transactional_backup.json"
        $Dir = $BackupDir
    }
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

# ---------------------------------------------------------
# Usuario alvo
# ---------------------------------------------------------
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

# ---------------------------------------------------------
# 1. Restauracao de pacotes (debloat)
# ---------------------------------------------------------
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

# ---------------------------------------------------------
# 2. Restauracao de configuracoes (transactional backup)
# ---------------------------------------------------------
Write-Host ""
Write-Host ">>> Restaurando configuracoes de sistema..."

# Funcao auxiliar para ler do transactional_backup.json
function Read-TxSetting([string]$Namespace, [string]$Key) {
    if (-not (Test-Path $TxBackup)) { return "__SKIP__" }
    try {
        $data = Get-Content $TxBackup | ConvertFrom-Json
        $settings = $data.original_settings
        $val = $settings."$Namespace/$Key"
        if ($null -eq $val) { return "__MISSING__" }
        return $val
    } catch {
        return "__ERROR__"
    }
}

# --- DNS Privado (CORRECAO CRITICA) ---
# O Android padrao usa private_dns_mode=opportunistic, nao 'hostname' com especificador vazio.
$DnsMode = Read-TxSetting "global" "private_dns_mode"
$DnsSpec = Read-TxSetting "global" "private_dns_specifier"

if ($DnsMode -in @("__MISSING__", "__ERROR__", "__SKIP__")) {
    Invoke-Adb @("shell", "settings", "put", "global", "private_dns_mode", "opportunistic") | Out-Null
    Invoke-Adb @("shell", "settings", "delete", "global", "private_dns_specifier") | Out-Null
    Write-Host "  - DNS Privado restaurado para padrao do sistema (oportunistico)"
} else {
    Invoke-Adb @("shell", "settings", "put", "global", "private_dns_mode", $DnsMode) | Out-Null
    if ($DnsSpec -and $DnsSpec -ne "None" -and $DnsSpec -ne "__MISSING__") {
        Invoke-Adb @("shell", "settings", "put", "global", "private_dns_specifier", $DnsSpec) | Out-Null
    } else {
        Invoke-Adb @("shell", "settings", "delete", "global", "private_dns_specifier") | Out-Null
    }
    Write-Host "  - DNS Privado restaurado: mode=$DnsMode specifier=$DnsSpec"
}

# --- Animacoes ---
foreach ($k in @("window_animation_scale", "transition_animation_scale", "animator_duration_scale")) {
    $Val = Read-TxSetting "global" $k
    if ($Val -in @("__MISSING__", "__ERROR__", "__SKIP__")) {
        Invoke-Adb @("shell", "settings", "put", "global", $k, "1.0") | Out-Null
    } else {
        Invoke-Adb @("shell", "settings", "put", "global", $k, $Val) | Out-Null
    }
}
Write-Host "  - Escala de animacoes restaurada"

# --- Telemetria / Privacy Sandbox ---
$SettingsMap = @{
    "global/ad_id_enabled" = "global"
    "secure/send_action_app_error" = "secure"
    "global/upload_apk_enable" = "global"
    "secure/upload_apk_enable" = "secure"
    "secure/upload_log_pref" = "secure"
    "secure/upload_debug_log_pref" = "secure"
    "secure/upload_log_pref_last_status_for_passport" = "secure"
    "global/passport_ad_status" = "global"
    "global/personalized_ad_enabled" = "global"
    "global/wifi_scan_always_enabled" = "global"
    "global/ble_scan_always_enabled" = "global"
}

foreach ($pair in $SettingsMap.Keys) {
    $ns = $SettingsMap[$pair]
    $key = $pair.Split("/")[1]
    $Val = Read-TxSetting $ns $key
    if ($Val -in @("__MISSING__", "__ERROR__", "__SKIP__")) {
        Invoke-Adb @("shell", "settings", "delete", $ns, $key) | Out-Null
    } else {
        Invoke-Adb @("shell", "settings", "put", $ns, $key, $Val) | Out-Null
    }
}

foreach ($flag in @("adservice_enabled", "topics_kill_switch", "adid_kill_switch",
                    "cobalt_logging_enabled", "measurement_kill_switch", "fledge_select_ads_kill_switch")) {
    $Val = Read-TxSetting "device_config/adservices" $flag
    if ($Val -in @("__MISSING__", "__ERROR__", "__SKIP__")) {
        Invoke-Adb @("shell", "cmd", "device_config", "delete", "adservices", $flag) | Out-Null
    } else {
        Invoke-Adb @("shell", "cmd", "device_config", "put", "adservices", $flag, $Val) | Out-Null
    }
}
Write-Host "  - Telemetria / Privacy Sandbox restaurados"

# --- AppOps e Standby Bucket (redes sociais e apps de corrida) ---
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

# --- Chrome ---
Invoke-Adb @("shell", "pm", "grant", "com.android.chrome", "android.permission.POST_NOTIFICATIONS") | Out-Null
Invoke-Adb @("shell", "cmd", "appops", "set", "com.android.chrome", "POST_NOTIFICATION", "default") | Out-Null
Write-Host "  - Notificacoes do Chrome restauradas"

# --- Buffer de logcat ---
Invoke-Adb @("logcat", "-G", "256K") | Out-Null
Write-Host "  - Buffer de logcat restaurado para 256K"

Write-Host ""
Write-Host "======================================================================"
Write-Host "  RESTAURACAO CONCLUIDA: $enabled reativado(s), $restored reinstalado(s), $failed falha(s)."
Write-Host "  Reinicie o celular para garantir que tudo volte ao normal."
Write-Host "======================================================================"