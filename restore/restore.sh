#!/usr/bin/env bash
# =============================================================================
# CleanHyperOS - Script de Restauracao (macOS / Linux)
#
# Reverte TODAS as alteracoes feitas pelo run_clean_hyperos.py, usando o
# backup de pacotes gerado na execucao (pasta backup_hyperos/).
#
# Uso:
#   ./restore.sh                         # se estiver dentro de backup_hyperos/<dispositivo>/
#   ./restore/restore.sh                 # se estiver na raiz do projeto
#   ./restore.sh <usuario>               # sobrescreve o usuario alvo (ex: 10)
#
# Este script NAO exige root. Ele apenas usa os mesmos comandos ADB
# (pm enable / pm install-existing / settings put) que a ferramenta usa.
# =============================================================================
# shellcheck disable=SC2094,SC2086
set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
ADB="${ADB:-adb}"

# ---------------------------------------------------------
# Localiza a pasta de backup do dispositivo
# ---------------------------------------------------------
BACKUP_DIR=""

# Caso 1: o script esta dentro de uma pasta de dispositivo (ex: backup_hyperos/Garnet_Global_4.0_17/)
if [ -f "$DIR/all_system_packages.txt" ]; then
  BACKUP_DIR="$DIR"
# Caso 2: executando da raiz do projeto (procura a primeira subpasta de backup_hyperos/)
elif [ -d "$DIR/../backup_hyperos" ]; then
  # Procura a subpasta mais recente com all_system_packages.txt
  CANDIDATE="$(find "$DIR/../backup_hyperos" -maxdepth 1 -type d -name '*' \
    -exec test -f "{}/all_system_packages.txt" \; -print 2>/dev/null | head -n 1)"
  if [ -n "$CANDIDATE" ]; then
    BACKUP_DIR="$CANDIDATE"
  fi
elif [ -d "$DIR/backup_hyperos" ]; then
  CANDIDATE="$(find "$DIR/backup_hyperos" -maxdepth 1 -type d -name '*' \
    -exec test -f "{}/all_system_packages.txt" \; -print 2>/dev/null | head -n 1)"
  if [ -n "$CANDIDATE" ]; then
    BACKUP_DIR="$CANDIDATE"
  fi
fi

if [ -z "$BACKUP_DIR" ]; then
  echo "ERRO: nao encontrei os arquivos de backup (all_system_packages.txt)."
  echo "      Eles sao gerados na pasta backup_hyperos/ toda vez que o"
  echo "      run_clean_hyperos.py roda. Se voce nunca rodou a ferramenta,"
  echo "      nao ha nada a reverter."
  exit 1
fi

SYS_LIST="$BACKUP_DIR/all_system_packages.txt"
DIS_LIST="$BACKUP_DIR/currently_disabled_packages.txt"
TX_BACKUP="$BACKUP_DIR/transactional_backup.json"

if ! command -v "$ADB" >/dev/null 2>&1; then
  echo "ERRO: adb nao encontrado no PATH."
  echo "      Instale com: brew install android-platform-tools"
  exit 1
fi

if ! "$ADB" get-state >/dev/null 2>&1; then
  echo "ERRO: nenhum dispositivo conectado/autorizado via ADB."
  echo "      Confira a Depuracao USB e aprove a conexao no celular."
  exit 1
fi

# ---------------------------------------------------------
# Usuario alvo
# ---------------------------------------------------------
RESTORE_USER="${1:-0}"
if [ -f "$BACKUP_DIR/target_user.txt" ]; then
  FILE_USER="$(tr -d '[:space:]' < "$BACKUP_DIR/target_user.txt")"
  if [ -n "$FILE_USER" ]; then
    RESTORE_USER="$FILE_USER"
  fi
fi

echo "======================================================================"
echo "   CLEANHYPEROS - RESTAURACAO"
echo "   Backup: $BACKUP_DIR"
echo "   Usuario alvo: $RESTORE_USER"
echo "======================================================================"

now_disabled="$("$ADB" shell pm list packages -d | tr -d '\r')"
now_installed="$("$ADB" shell pm list packages | tr -d '\r')"

restored=0
enabled=0
failed=0

# ---------------------------------------------------------
# 1. Restauracao de pacotes (debloat)
# ---------------------------------------------------------
while IFS= read -r line; do
  pkg="${line#package:}"
  [ -z "$pkg" ] && continue

  # So mexe em pacotes de sistema que existiam no backup
  grep -qx "package:$pkg" "$SYS_LIST" || continue
  # Nao reativa o que ja estava desativado ANTES do CleanHyperOS rodar
  grep -qx "package:$pkg" "$DIS_LIST" && continue

  if printf '%s\n' "$now_disabled" | grep -qx "package:$pkg"; then
    out="$("$ADB" shell pm enable --user "$RESTORE_USER" "$pkg" 2>&1 | tr -d '\r')"
    case "$out" in
      *enabled*|*Success*) echo "  [REATIVADO]   $pkg"; enabled=$((enabled+1)) ;;
      *) echo "  [FALHA]       $pkg -> $out"; failed=$((failed+1)) ;;
    esac
  elif ! printf '%s\n' "$now_installed" | grep -qx "package:$pkg"; then
    out="$("$ADB" shell pm install-existing --user "$RESTORE_USER" "$pkg" 2>&1 | tr -d '\r')"
    case "$out" in
      *Success*) echo "  [REINSTALADO] $pkg"; restored=$((restored+1)) ;;
      *) echo "  [FALHA]       $pkg -> $out"; failed=$((failed+1)) ;;
    esac
  fi
done < "$SYS_LIST"

# ---------------------------------------------------------
# 2. Restauracao de configuracoes (transactional backup)
# ---------------------------------------------------------
echo ""
echo ">>> Restaurando configuracoes de sistema..."

# Funcao auxiliar para ler do transactional_backup.json (via python3 se disponível)
read_tx_setting() {
  # read_tx_setting <namespace> <key>
  local ns="$1" key="$2"
  if [ -f "$TX_BACKUP" ] && command -v python3 >/dev/null 2>&1; then
    python3 -c "
import json, sys
try:
    with open('$TX_BACKUP', 'r', encoding='utf-8') as f:
        data = json.load(f)
    settings = data.get('original_settings', {})
    val = settings.get('$ns/$key')
    if val is None:
        print('__MISSING__')
    else:
        print(val)
except Exception:
    print('__ERROR__')
" 2>/dev/null
  else
    echo "__SKIP__"
  fi
}

# --- DNS Privado (CORRECAO CRITICA) ---
# O Android padrao usa private_dns_mode=opportunistic, nao 'hostname' com especificador vazio.
DNS_MODE="$(read_tx_setting global private_dns_mode)"
DNS_SPEC="$(read_tx_setting global private_dns_specifier)"

if [ "$DNS_MODE" = "__MISSING__" ] || [ "$DNS_MODE" = "__ERROR__" ] || [ "$DNS_MODE" = "__SKIP__" ]; then
  # Fallback: restaura para o padrao do Android (oportunistico)
  "$ADB" shell settings put global private_dns_mode opportunistic >/dev/null 2>&1
  "$ADB" shell settings delete global private_dns_specifier >/dev/null 2>&1
  echo "  - DNS Privado restaurado para padrao do sistema (oportunistico)"
else
  "$ADB" shell settings put global private_dns_mode "$DNS_MODE" >/dev/null 2>&1
  if [ -n "$DNS_SPEC" ] && [ "$DNS_SPEC" != "None" ]; then
    "$ADB" shell settings put global private_dns_specifier "$DNS_SPEC" >/dev/null 2>&1
  else
    "$ADB" shell settings delete global private_dns_specifier >/dev/null 2>&1
  fi
  echo "  - DNS Privado restaurado: mode=$DNS_MODE specifier=$DNS_SPEC"
fi

# --- Animacoes ---
for k in window_animation_scale transition_animation_scale animator_duration_scale; do
  VAL="$(read_tx_setting global "$k")"
  if [ "$VAL" = "__MISSING__" ] || [ "$VAL" = "__ERROR__" ] || [ "$VAL" = "__SKIP__" ]; then
    "$ADB" shell settings put global "$k" 1.0 >/dev/null 2>&1
  else
    "$ADB" shell settings put global "$k" "$VAL" >/dev/null 2>&1
  fi
done
echo "  - Escala de animacoes restaurada"

# --- Telemetria / Privacy Sandbox ---
# Restaura cada setting para seu valor original (ou remove se nao existia antes)
declare -A SETTINGS_MAP=(
  ["global/ad_id_enabled"]="global"
  ["secure/send_action_app_error"]="secure"
  ["global/upload_apk_enable"]="global"
  ["secure/upload_apk_enable"]="secure"
  ["secure/upload_log_pref"]="secure"
  ["secure/upload_debug_log_pref"]="secure"
  ["secure/upload_log_pref_last_status_for_passport"]="secure"
  ["global/passport_ad_status"]="global"
  ["global/personalized_ad_enabled"]="global"
  ["global/wifi_scan_always_enabled"]="global"
  ["global/ble_scan_always_enabled"]="global"
)

for pair in "${!SETTINGS_MAP[@]}"; do
  ns="${SETTINGS_MAP[$pair]}"
  key="${pair#*/}"
  VAL="$(read_tx_setting "$ns" "$key")"
  if [ "$VAL" = "__MISSING__" ] || [ "$VAL" = "__ERROR__" ] || [ "$VAL" = "__SKIP__" ]; then
    "$ADB" shell settings delete "$ns" "$key" >/dev/null 2>&1
  else
    "$ADB" shell settings put "$ns" "$key" "$VAL" >/dev/null 2>&1
  fi
done

# device_config flags
for flag in adservice_enabled topics_kill_switch adid_kill_switch \
            cobalt_logging_enabled measurement_kill_switch fledge_select_ads_kill_switch; do
  VAL="$(read_tx_setting "device_config/adservices" "$flag")"
  if [ "$VAL" = "__MISSING__" ] || [ "$VAL" = "__ERROR__" ] || [ "$VAL" = "__SKIP__" ]; then
    "$ADB" shell cmd device_config delete adservices "$flag" >/dev/null 2>&1
  else
    "$ADB" shell cmd device_config put adservices "$flag" "$VAL" >/dev/null 2>&1
  fi
done
echo "  - Telemetria / Privacy Sandbox restaurados"

# --- AppOps e Standby Bucket (redes sociais e apps de corrida) ---
socials="com.zhiliaoapp.musically com.twitter.android com.facebook.katana
com.instagram.android com.instagram.barcelona com.spotify.music
com.taxis99 com.ubercab sinet.startup.inDriver"
for app in $socials; do
  for op in RUN_IN_BACKGROUND RUN_ANY_IN_BACKGROUND READ_CLIPBOARD READ_CONTACTS \
            COARSE_LOCATION FINE_LOCATION ACTIVITY_RECOGNITION POST_NOTIFICATION; do
    "$ADB" shell cmd appops set "$app" "$op" default >/dev/null 2>&1
  done
  "$ADB" shell am set-standby-bucket "$app" active >/dev/null 2>&1
  "$ADB" shell dumpsys deviceidle whitelist "+$app" >/dev/null 2>&1
done
echo "  - Isolamento de redes sociais / corridas removido"

# --- Chrome ---
"$ADB" shell pm grant com.android.chrome android.permission.POST_NOTIFICATIONS >/dev/null 2>&1
"$ADB" shell cmd appops set com.android.chrome POST_NOTIFICATION default >/dev/null 2>&1
echo "  - Notificacoes do Chrome restauradas"

# --- Buffer de logcat ---
"$ADB" logcat -G 256K >/dev/null 2>&1
echo "  - Buffer de logcat restaurado para 256K"

echo ""
echo "======================================================================"
echo "  RESTAURACAO CONCLUIDA: $enabled reativado(s), $restored reinstalado(s), $failed falha(s)."
echo "  Reinicie o celular para garantir que tudo volte ao normal."
echo "======================================================================"