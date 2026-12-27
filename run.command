#!/usr/bin/env bash
# =============================================================================
# CleanHyperOS - Inicializador para macOS (duplo clique)
#
# Verifica se Python 3 e ADB estao instalados (procurando tambem em caminhos
# padrao do Homebrew e Android SDK) e executa run_clean_hyperos.py.
# NAO baixa nem executa instaladores silenciosamente: se faltar algo, usa
# somente o Homebrew oficial (quando disponivel) ou mostra instrucoes manuais.
# =============================================================================
set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR" || exit 1

# Garante que o Homebrew (Apple Silicon e Intel) esteja no PATH mesmo quando
# o script e aberto por duplo clique no Finder.
for p in /opt/homebrew/bin /usr/local/bin "$HOME/Library/Android/sdk/platform-tools"; do
  if [ -d "$p" ]; then
    case ":$PATH:" in
      *":$p:"*) ;;
      *) PATH="$p:$PATH" ;;
    esac
  fi
done
export PATH

clear 2>/dev/null || true

echo "======================================================================"
echo "             CleanHyperOS - Inicializador para macOS"
echo "======================================================================"
echo ""
echo "[INFO] Este inicializador apenas verifica se Python 3 e ADB ja existem"
echo "       no seu Mac e, em seguida, executa run_clean_hyperos.py."
echo "       Ele NAO baixa nem executa instaladores silenciosamente."
echo "       Se faltar alguma dependencia e o Homebrew estiver instalado,"
echo "       ele usa o Homebrew oficial exibindo o nome do pacote na tela."
echo ""

pause_exit() {
  local code="${1:-0}"
  echo ""
  read -r -p "Pressione ENTER para fechar esta janela..." _ || true
  exit "$code"
}

if [ ! -f "$DIR/run_clean_hyperos.py" ]; then
  echo "[X] Erro: run_clean_hyperos.py nao encontrado na mesma pasta."
  echo "    Mantenha run.command junto dos outros arquivos extraidos do projeto."
  pause_exit 1
fi

# 1. Verificar Python 3
if ! command -v python3 >/dev/null 2>&1; then
  echo "[!] Python 3 nao foi encontrado no seu Mac."
  if command -v brew >/dev/null 2>&1; then
    echo "[*] Instalando Python 3 via Homebrew..."
    echo "    Pacote: python3"
    if ! brew install python3; then
      echo ""
      echo "[X] O Homebrew nao conseguiu instalar o Python 3 automaticamente."
      echo "    Instale manualmente em: https://www.python.org/downloads/macos/"
      pause_exit 1
    fi
  else
    echo ""
    echo "[X] O Homebrew nao esta disponivel neste Mac."
    echo "    Instale o Python 3 manualmente (leva 1 minuto):"
    echo "      1. Abra https://www.python.org/downloads/macos/"
    echo "      2. Baixe e instale o pacote oficial"
    echo "      3. De duplo clique neste arquivo (run.command) novamente"
    pause_exit 1
  fi
fi

# 2. Verificar ADB (Android Debug Bridge)
if ! command -v adb >/dev/null 2>&1; then
  echo "[!] ADB (Android Debug Bridge) nao foi encontrado no sistema."
  if command -v brew >/dev/null 2>&1; then
    echo "[*] Instalando Android Platform Tools via Homebrew..."
    echo "    Pacote: android-platform-tools"
    if ! brew install --cask android-platform-tools; then
      echo "[AVISO] Nao foi possivel instalar o ADB via Homebrew."
      echo "        Instale manualmente em: https://developer.android.com/tools/releases/platform-tools"
    fi
  else
    echo "[AVISO] O Homebrew nao foi encontrado para instalar o ADB."
    echo "        Instale o Homebrew (https://brew.sh) e rode:"
    echo "          brew install --cask android-platform-tools"
    echo "        Ou baixe manualmente em:"
    echo "          https://developer.android.com/tools/releases/platform-tools"
  fi
fi

echo "[OK] Ambiente pronto! Iniciando CleanHyperOS..."
echo ""

python3 "$DIR/run_clean_hyperos.py" "$@"
status=$?

pause_exit "$status"
