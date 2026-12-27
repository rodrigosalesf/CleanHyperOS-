#!/usr/bin/env bash
# =============================================================================
# CleanHyperOS - Script de Restauracao (macOS / Linux)
#
# Reverte TODAS as alteracoes feitas pelo run_clean_hyperos.py, usando o
# backup de pacotes gerado na execucao (pasta backup_hyperos/).
#
# Uso:
#   ./restore.sh                 # se estiver dentro de backup_hyperos/
#   ./restore/restore.sh         # se estiver na raiz do projeto (procura em ../backup_hyperos)
#
# Este script NAO exige root. Ele apenas usa os mesmos comandos ADB
# (pm enable / pm install-existing / settings put) que a ferramenta usa.
# =============================================================================
# shellcheck disable=SC2094,SC2086
#   SC2094: "$SYS_LIST"/"$DIS_LIST" sao apenas LIDOS por este script
#           (grep + loop de leitura). Nenhuma escrita acontece neles, entao o
#           aviso de "ler e escrever o mesmo arquivo" nao se aplica.
#   SC2086: a divisao de `set -- $pair` e INTENCIONAL — a linha e
#           "<namespace> <chave>" e precisamos de $1 e $2 separados.
set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
ADB="${ADB:-adb}"

# Localiza a pasta de backup: ao lado do proprio script ou em ../backup_hyperos
if [ -f "$DIR/all_system_packages.txt" ]; then
  BACKUP_DIR="$DIR"
elif [ -f "$DIR/../backup_hyperos/all_system_packages.txt" ]; then
  BACKUP_DIR="$(cd "$DIR/../backup_hyperos" && pwd)"
else
  echo "ERRO: nao encontrei os arquivos de backup (all_system_packages.txt)."
  echo "      Eles sao gerados na pasta backup_hyperos/ toda vez que o"
  echo "      run_clean_hyperos.py roda. Se voce nunca rodou a ferramenta,"
  echo "      nao ha nada a reverter."
  exit 1
fi

SYS_LIST="$BACKUP_DIR/all_system_packages.txt"
DIS_LIST="$BACKUP_DIR/currently_disabled_packages.txt"

if ! command -v "$ADB" >/dev/null 2>&1; then
  echo "ERRO: adb nao encontrado no PATH."
  echo "      Instale com: brew install android-platform-tools"
  exit 1
fi

if ! "$ADB" get-state >/dev/null 2>&1; then
  echo "ERRO: nenhum dispositivo conectado/autorizado via ADB."
  echo "      Confira a Depuração USB e aprove a conexao no celular."
  exit 1
fi

# Usuario alvo: le do target_user.txt (salvo pelo run_clean_hyperos.py)
# ou usa o padrao 0 (usuario principal). Aceita sobrescricao via $1.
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

echo ""
echo ">>> Restaurando configuracoes de sistema..."

# DNS Privado -> padrao do Android (oportunistic / sem especificador)
"$ADB" shell settings put global private_dns_mode hostname >/dev/null
"$ADB" shell settings put global private_dns_specifier "" >/dev/null
echo "  - DNS Privado restaurado (padrao do sistema)"

# Animacoes -> 1.0x
for k in window_animation_scale transition_animation_scale animator_duration_scale; do
  "$ADB" shell settings put global "$k" 1.0 >/dev/null
done
echo "  - Escala de animacoes restaurada para 1.0x"

# Telemetria / Privacy Sandbox -> remove as chaves criadas (volta ao default)
for pair in "global ad_id_enabled" "secure send_action_app_error" \
            "global upload_apk_enable" "secure upload_apk_enable" \
            "secure upload_log_pref" "secure upload_debug_log_pref" \
            "secure upload_log_pref_last_status_for_passport" \
            "global passport_ad_status" "global personalized_ad_enabled"; do
  set -- $pair
  "$ADB" shell settings delete "$1" "$2" >/dev/null
done
"$ADB" shell settings put global wifi_scan_always_enabled 1 >/dev/null
"$ADB" shell settings put global ble_scan_always_enabled 1 >/dev/null

for flag in adservice_enabled topics_kill_switch adid_kill_switch \
            cobalt_logging_enabled measurement_kill_switch fledge_select_ads_kill_switch; do
  "$ADB" shell cmd device_config delete adservices "$flag" >/dev/null
done
echo "  - Telemetria / Privacy Sandbox restaurados"

# Redes sociais e apps de corrida -> appops de volta ao padrao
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

# Chrome
"$ADB" shell pm grant com.android.chrome android.permission.POST_NOTIFICATIONS >/dev/null 2>&1
"$ADB" shell cmd appops set com.android.chrome POST_NOTIFICATION default >/dev/null 2>&1
echo "  - Notificacoes do Chrome restauradas"

# Buffer de logcat
"$ADB" logcat -G 256K >/dev/null 2>&1
echo "  - Buffer de logcat restaurado para 256K"

echo ""
echo "======================================================================"
echo "  RESTAURACAO CONCLUIDA: $enabled reativado(s), $restored reinstalado(s), $failed falha(s)."
echo "  Reinicie o celular para garantir que tudo volte ao normal."
echo "======================================================================"
