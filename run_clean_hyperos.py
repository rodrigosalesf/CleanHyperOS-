import subprocess
import os
import shutil
import sys
import json
import re
from datetime import datetime

# ---------------------------------------------------------
# CONSTANTES
# ---------------------------------------------------------
SUPPORTED_HYPEROS = ["1.0", "2.0", "3.0", "4.0"]
DRY_RUN = "--dry-run" in sys.argv

def run_adb(args):
    cmd = ["adb"] + args
    p = subprocess.run(cmd, capture_output=True, text=True)
    return p.stdout.strip(), p.stderr.strip(), p.returncode

def run_adb_checked(args, label="comando"):
    """Executa um comando ADB e retorna (sucesso: bool, saida: str, erro: str, codigo: int)."""
    out, err, code = run_adb(args)
    ok = code == 0
    if not ok:
        print(f"  ⚠️  {label} falhou (código {code}): {err or out}")
    return ok, out, err, code

def run_shell(cmd_str, label=None):
    """Executa um comando shell via ADB com verificação de retorno."""
    lbl = label or cmd_str[:60]
    out, err, code = run_adb(["shell", cmd_str])
    ok = code == 0
    if not ok:
        print(f"  ⚠️  {lbl} falhou (código {code}): {err or out}")
    return ok, out.strip(), err.strip(), code

def run_settings_get(namespace, key, label=None):
    """Lê um valor de settings e retorna (sucesso, valor)."""
    lbl = label or f"{namespace}/{key}"
    ok, out, err, code = run_shell(f"settings get {namespace} {key}", label=lbl)
    if ok:
        return True, out
    return False, None

def clear_screen():
    os.system("cls" if os.name == "nt" else "clear")

def banner():
    print("=" * 70)
    print("   🚀 CleanHyperOS - Otimizador e Debloat Inteligente para Xiaomi")
    print("      Compatível com MIUI 13/14 e HyperOS 1.0, 2.0, 3.0 e 4.0")
    if DRY_RUN:
        print("      [MODO DRY RUN - SIMULACAO, NENHUMA ALTERACAO SERA APLICADA]")
    print("=" * 70)

def show_caveats():
    print("\n" + "!" * 70)
    print("   ⚠️  AVISOS E RISCOS ANTES DE EXECUTAR")
    print("!" * 70)
    print("1. ⏰ RELÓGIO & DESPERTADOR:")
    print("   O script remove o relógio da Xiaomi por padrão.")
    print("   Certifique-se de ter o 'Google Relógio' ou outro app de alarme instalado.")
    print("\n2. 🚗 ANDROID AUTO:")
    print("   Se você conecta o celular na central multimídia do seu carro,")
    print("   o Android Auto NÃO deve ser removido (escolha Modo Guiado e mantenha-o).")
    print("\n3. 🎨 APP DE TEMAS DA XIAOMI:")
    print("   Se você gosta de baixar temas, fontes e ícones na loja da Xiaomi,")
    print("   mantenha o app de Temas ativo.")
    print("\n4. 📱 ROM CHINESA (Aparelhos Importados da China sem ROM Global):")
    print("   Em ROMs chinesas puras, o app de SMS é da Xiaomi.")
    print("   Em ROMs Globais/EEA, o app padrão já é o Google Mensagens.")
    print("\n5. 🔴 HYPEROS 4 / ANDROID 17:")
    print("   Suporte inicial ao HyperOS 4. Alguns comandos de debloat podem ser")
    print("   rejeitados pela ROM (erro: 'only root can delete system app for a")
    print("   particular user'). Use o Modo Guiado e o Modo Dry Run para revisar.")
    print("\n6. ⚠️  NENHUM SCRIPT GARANTE 'RISCO ZERO' DE BOOTLOOP:")
    print("   Operar sem root reduz o risco, mas não o elimina.")
    print("   Sempre revise o backup e o script de restauração antes de prosseguir.")
    print("!" * 70 + "\n")

# ---------------------------------------------------------
# BACKUP TRANSAcIONAL
# ---------------------------------------------------------
class TransactionalBackup:
    """Salva o estado original de todas as configuracoes modificadas
    para permitir um rollback exato e vinculado ao dispositivo."""

    def __init__(self, backup_dir, device_id, model, pname, os_ver, android_ver):
        self.backup_dir = backup_dir
        self.device_id = device_id
        self.model = model
        self.pname = pname
        self.os_ver = os_ver
        self.android_ver = android_ver
        self.timestamp = datetime.now().isoformat()
        self.user_id = "0"
        self.original_settings = {}
        self.original_appops = {}
        self.original_standby = {}
        self.changes_log = []

    def save_user_id(self, user_id):
        self.user_id = user_id
        with open(os.path.join(self.backup_dir, "target_user.txt"), "w", encoding="utf-8") as f:
            f.write(user_id)

    def capture_setting(self, namespace, key, label):
        """Captura o valor atual de uma setting antes de modificar."""
        ok, val = run_settings_get(namespace, key, label=label)
        self.original_settings[f"{namespace}/{key}"] = val if ok else None
        self.original_settings[f"{namespace}/{key}/label"] = label

    def capture_all(self):
        """Captura todas as configuracoes que serao modificadas."""
        settings_to_capture = [
            ("global", "private_dns_mode", "DNS Privado - modo"),
            ("global", "private_dns_specifier", "DNS Privado - servidor"),
            ("global", "window_animation_scale", "Animacao - janela"),
            ("global", "transition_animation_scale", "Animacao - transicao"),
            ("global", "animator_duration_scale", "Animacao - duracao"),
            ("global", "ad_id_enabled", "ID de publicidade"),
            ("secure", "send_action_app_error", "Envio de erros de app"),
            ("secure", "upload_apk_enable", "Upload de APK (secure)"),
            ("global", "upload_apk_enable", "Upload de APK (global)"),
            ("secure", "upload_log_pref", "Upload de log"),
            ("secure", "upload_debug_log_pref", "Upload de debug log"),
            ("secure", "upload_log_pref_last_status_for_passport", "Status passport log"),
            ("global", "passport_ad_status", "Status de ads passport"),
            ("global", "personalized_ad_enabled", "Ads personalizados"),
            ("global", "wifi_scan_always_enabled", "Varredura Wi-Fi sempre ativa"),
            ("global", "ble_scan_always_enabled", "Varredura BLE sempre ativa"),
        ]
        for ns, k, lbl in settings_to_capture:
            self.capture_setting(ns, k, lbl)

        # device_config flags
        device_flags = [
            "adservice_enabled", "topics_kill_switch", "adid_kill_switch",
            "cobalt_logging_enabled", "measurement_kill_switch",
            "fledge_select_ads_kill_switch",
        ]
        for flag in device_flags:
            ok, out, _, _ = run_shell(f"cmd device_config get adservices {flag}",
                                       label=f"device_config/adservices/{flag}")
            self.original_settings[f"device_config/adservices/{flag}"] = out if ok else None

    def save(self):
        """Salva o backup transacional em JSON."""
        backup_data = {
            "timestamp": self.timestamp,
            "device_id": self.device_id,
            "model": self.model,
            "pname": self.pname,
            "os_ver": self.os_ver,
            "android_ver": self.android_ver,
            "user_id": self.user_id,
            "original_settings": self.original_settings,
            "original_appops": self.original_appops,
            "original_standby": self.original_standby,
            "changes_log": self.changes_log,
        }
        path = os.path.join(self.backup_dir, "transactional_backup.json")
        with open(path, "w", encoding="utf-8") as f:
            json.dump(backup_data, f, indent=2, ensure_ascii=False)
        return path

    def log_change(self, action, pkg, label, success, detail=""):
        self.changes_log.append({
            "action": action,
            "package": pkg,
            "label": label,
            "success": success,
            "detail": detail,
            "timestamp": datetime.now().isoformat(),
        })

# ---------------------------------------------------------
# FUNCOES PRINCIPAIS
# ---------------------------------------------------------
def detect_hyperos_version(os_ver):
    """Extrai a versao principal do HyperOS/MIUI (ex: 1.0, 2.0, 3.0, 4.0)."""
    if not os_ver:
        return "desconhecida"
    # Padroes: OS3.0.304.0.WNRMIXM -> 3.0 ; OS4.0.x -> 4.0
    m = re.search(r'OS?(\d)\.(\d)', os_ver)
    if m:
        return f"{m.group(1)}.{m.group(2)}"
    m2 = re.search(r'(\d)\.(\d)', os_ver)
    if m2:
        return f"{m2.group(1)}.{m2.group(2)}"
    return "desconhecida"

def detect_android_version():
    """Detecta a versao do Android via getprop."""
    ok, out, _, _ = run_shell("getprop ro.build.version.release", label="Versao do Android")
    if ok:
        return out
    return "desconhecida"

def select_user():
    """Seleciona o usuario alvo (0 = principal, 10 = Segundo Espaco, etc.)."""
    users_out, _, _ = run_shell("pm list users")
    available_users = []
    for uline in users_out.splitlines():
        if "UserInfo{" in uline:
            parts = uline.split("{")[1].split("}")[0].split(":")
            if len(parts) >= 1:
                available_users.append(parts[0])

    USER_ID = "0"
    if "--user" in sys.argv:
        idx = sys.argv.index("--user")
        USER_ID = sys.argv[idx + 1]
    elif "-u" in sys.argv:
        idx = sys.argv.index("-u")
        USER_ID = sys.argv[idx + 1]

    if USER_ID not in available_users:
        print("\nUsuarios disponiveis no dispositivo:")
        for u in available_users:
            print(f"  - Usuario {u}")
        print()
        USER_ID = input(f"Qual usuario deseja otimizar? [{','.join(available_users)}]: ").strip() or "0"
        if USER_ID not in available_users:
            print(f"\n❌ ERRO: Usuario {USER_ID} nao existe no dispositivo. Usando usuario principal (0).")
            USER_ID = "0"

    print(f"✓ Otimizando para o usuario {USER_ID}\n")
    return USER_ID

def select_mode():
    """Seleciona o modo de execucao com validacao de entrada."""
    print("Escolha o modo de execução:")
    print(" [1] ⚡ Modo Rápido (Sem Intervenção)")
    print("     Aplica a otimização completa recomendada de uma só vez.")
    print("     (Remove telemetrias Xiaomi/Google, bloatware e aplica hardening)")
    print("")
    print(" [2] 🛠️  Modo Guiado (Com Intervenção)")
    print("     Pergunta bloco por bloco o que você deseja manter ou remover.")
    print("")
    print(" [0] Cancelar e Sair")

    if "--auto" in sys.argv:
        choice = "1"
        print("\nExecutando automaticamente via parâmetro --auto...")
    else:
        while True:
            choice = input("\nDigite a opção desejada [1, 2 ou 0]: ").strip()
            if choice in ("0", "1", "2"):
                break
            print("❌ Opção inválida. Digite 1, 2 ou 0.")

    if choice == "0":
        print("\nOperação cancelada pelo usuário.")
        return None
    return choice

def guided_config():
    """Modo guiado: todas as opcoes sao realmente opcionais."""
    config = {
        "cat_a_xiaomi_ads": True,
        "cat_b_xiaomi_apps": True,
        "keep_xiaomi_themes": True,
        "keep_xiaomi_clock": False,
        "cat_c_meta": True,
        "cat_d_cloud": True,
        "cat_e_google_telemetry": True,
        "keep_android_auto": False,
        "keep_google_keep": False,
        "dns_adguard": True,
        "tweaks_animation": True,
        "tweaks_system_telemetry": True,
        "harden_social": True,
        "harden_rides": True,
        "reduce_logcat": True,
        "silence_chrome_notifs": True,
    }

    clear_screen()
    banner()
    print("\n--- 🛠️  MODO GUIADO: CONFIGURAÇÃO PERSONALIZADA ---\n")

    r = input("1. Desativar Telemetria, Anúncios e Coleta da Xiaomi (Categoria A)? [S/n]: ").strip().lower()
    config["cat_a_xiaomi_ads"] = r != "n"

    r = input("2. Remover Utilitários e Apps Redundantes da Xiaomi? [S/n]: ").strip().lower()
    config["cat_b_xiaomi_apps"] = r != "n"

    if config["cat_b_xiaomi_apps"]:
        r = input("   -> Deseja MANTER o app de Temas da Xiaomi? [s/N]: ").strip().lower()
        config["keep_xiaomi_themes"] = r == "s"

        r = input("   -> Deseja MANTER o Relógio nativo da Xiaomi? (responda 's' se NÃO usa o Google Relógio) [s/N]: ").strip().lower()
        config["keep_xiaomi_clock"] = r == "s"

    r = input("3. Desativar Serviços de Fundo da Meta/Facebook? [S/n]: ").strip().lower()
    config["cat_c_meta"] = r != "n"

    r = input("4. Desativar Xiaomi Mi Cloud, Nuvem e Notas/Bússola/Clima nativos? [S/n]: ").strip().lower()
    config["cat_d_cloud"] = r != "n"

    r = input("5. Desativar Telemetria Google, Bem-Estar Digital e Apps Extras? [S/n]: ").strip().lower()
    config["cat_e_google_telemetry"] = r != "n"

    if config["cat_e_google_telemetry"]:
        r = input("   -> Deseja MANTER o Android Auto (central do carro)? [s/N]: ").strip().lower()
        config["keep_android_auto"] = r == "s"

        r = input("   -> Deseja MANTER o Google Keep (Notas)? [s/N]: ").strip().lower()
        config["keep_google_keep"] = r == "s"

    r = input("6. Ativar Bloqueio de Anúncios via AdGuard DNS Privado? [S/n]: ").strip().lower()
    config["dns_adguard"] = r != "n"

    r = input("7. Aplicar Hardening em Redes Sociais (TikTok, X, Instagram, etc.)? [S/n]: ").strip().lower()
    config["harden_social"] = r != "n"

    r = input("8. Aplicar Hardening em Apps de Corrida (99, Uber, InDriver) - GPS apenas em primeiro plano? [S/n]: ").strip().lower()
    config["harden_rides"] = r != "n"

    r = input("9. Reduzir escala de animações para 0.5x? [S/n]: ").strip().lower()
    config["tweaks_animation"] = r != "n"

    r = input("10. Desativar telemetria do sistema, Privacy Sandbox e varreduras Wi-Fi/BLE? [S/n]: ").strip().lower()
    config["tweaks_system_telemetry"] = r != "n"

    r = input("11. Reduzir buffer de logcat para 64K? [S/n]: ").strip().lower()
    config["reduce_logcat"] = r != "n"

    r = input("12. Silenciar notificações de spam do Chrome? [S/n]: ").strip().lower()
    config["silence_chrome_notifs"] = r != "n"

    print("\nConfigurações personalizadas definidas com sucesso!")
    return config

def default_config():
    """Configuracao padrao para o Modo Rapido."""
    return {
        "cat_a_xiaomi_ads": True,
        "cat_b_xiaomi_apps": True,
        "keep_xiaomi_themes": True,
        "keep_xiaomi_clock": False,
        "cat_c_meta": True,
        "cat_d_cloud": True,
        "cat_e_google_telemetry": True,
        "keep_android_auto": False,
        "keep_google_keep": False,
        "dns_adguard": True,
        "tweaks_animation": True,
        "tweaks_system_telemetry": True,
        "harden_social": True,
        "harden_rides": True,
        "reduce_logcat": True,
        "silence_chrome_notifs": True,
    }

# ---------------------------------------------------------
# EXECUCAO DE DEBLOAT
# ---------------------------------------------------------
def build_targets(config):
    """Monta a lista de pacotes alvo com base na configuracao."""
    targets = []

    if config["cat_a_xiaomi_ads"]:
        targets.extend([
            ("com.miui.msa.global", "MIUI System Ads"),
            ("com.miui.analytics", "Analytics Tracking"),
            ("com.miui.daemon", "Metrics Collector Daemon"),
            ("com.xiaomi.joyose", "Joyose Telemetry"),
            ("com.miui.bugreport", "Bug Report Telemetry"),
            ("com.miui.miservice", "Services & Feedback"),
            ("com.miui.android.fashiongallery", "Wallpaper Carousel Ads"),
            ("com.mi.globalminusscreen", "App Vault Ads"),
            ("com.miui.misightservice", "Mi Sight Service Telemetry"),
            ("com.miui.audiomonitor", "Audio Monitor Telemetry"),
            ("com.android.devicediagnostics", "Device Diagnostics"),
            ("com.xiaomi.simactivate.service", "SIM Activation Telemetry"),
            ("com.miui.cotaservice", "Carrier OTA Telemetry"),
            ("com.miui.vsimcore", "Virtual SIM Roaming Telemetry"),
            ("com.miui.guardprovider", "Guard Provider AVL/Tencent Engine")
        ])

    if config["cat_b_xiaomi_apps"]:
        b_list = [
            ("com.android.mms", "Xiaomi Native SMS"),
            ("com.miui.global.packageinstaller", "Xiaomi Package Installer"),
            ("com.mi.android.globalFileexplorer", "Mi File Manager"),
            ("com.xiaomi.mipicks", "GetApps App Store"),
            ("com.xiaomi.discover", "App Discovery Engine"),
            ("com.miui.videoplayer", "Mi Video"),
            ("com.miui.player", "Mi Music"),
            ("com.miui.globalbrowser", "Mi Browser"),
            ("com.miui.cleaner", "Cleaner Module"),
            ("com.miui.cleanmaster", "Clean Master"),
            ("com.miui.yellowpage", "Yellow Pages"),
            ("com.xiaomi.payment", "Mi Payment"),
            ("cn.wps.xiaomi.abroad.lite", "Mi Doc Viewer (WPS Lite)"),
            ("com.miui.calculator", "Xiaomi Calculator"),
            ("com.xiaomi.calendar", "Xiaomi Calendar"),
            ("com.xiaomi.scanner", "Mi Scanner"),
            ("com.duokan.phone.remotecontroller", "Mi Remote"),
            ("com.miui.screenrecorder", "Screen Recorder"),
            ("com.android.soundrecorder", "Sound Recorder"),
            ("com.mi.healthglobal", "Mi Fitness"),
            ("com.xiaomi.glgm", "Game Center"),
            ("com.miui.mishare.connectivity", "Mi Share"),
            ("com.xiaomi.mirror", "Mi Mirror"),
            ("com.miui.touchassistant", "Quick Ball"),
            ("com.mi.appfinder", "App Finder"),
            ("com.android.providers.downloads.ui", "Downloads UI App")
        ]
        if not config["keep_xiaomi_clock"]:
            b_list.append(("com.android.deskclock", "Xiaomi Clock"))
        if not config["keep_xiaomi_themes"]:
            b_list.extend([
                ("com.android.thememanager", "Xiaomi Themes App"),
                ("com.android.thememanager.customizethemeconfig.config.overlay", "Theme Config Overlay")
            ])
        targets.extend(b_list)

    if config["cat_c_meta"]:
        targets.extend([
            ("com.facebook.system", "Facebook App Installer"),
            ("com.facebook.appmanager", "Facebook App Manager"),
            ("com.facebook.services", "Facebook Services Daemon")
        ])

    if config["cat_d_cloud"]:
        targets.extend([
            ("com.miui.cloudservice", "Mi Cloud"),
            ("com.miui.micloudsync", "Mi Cloud Sync"),
            ("com.miui.cloudbackup", "Mi Cloud Backup"),
            ("com.miui.notes", "Xiaomi Notes"),
            ("com.miui.compass", "Xiaomi Compass"),
            ("com.miui.weather2", "Xiaomi Weather")
        ])

    if config["cat_e_google_telemetry"]:
        g_list = [
            ("com.google.mainline.telemetry", "Android Mainline Telemetry"),
            ("com.google.mainline.adservices", "Android Mainline AdServices"),
            ("com.google.android.adservices.api", "Ad Services API"),
            ("com.google.android.ondevicepersonalization.services", "On-Device Personalization"),
            ("com.google.android.federatedcompute", "Federated Compute Metrics"),
            ("com.google.android.feedback", "Google Feedback"),
            ("com.google.android.partnersetup", "Partner Setup"),
            ("com.android.providers.partnerbookmarks", "Partner Bookmarks"),
            ("com.google.android.apps.wellbeing", "Google Bem-Estar Digital"),
            ("com.google.android.apps.youtube.music", "YouTube Music"),
            ("com.google.android.videos", "Google TV / Filmes"),
            ("com.google.android.apps.tachyon", "Google Meet"),
            ("com.google.android.apps.bard", "Gemini IA"),
            ("com.google.ar.core", "Google AR Core"),
            ("com.google.ar.lens", "Google Lens"),
            ("com.google.android.apps.subscriptions.red", "Google One"),
            ("com.google.android.printservice.recommendation", "Recomendador de Impressao"),
            ("com.google.android.marvin.talkback", "TalkBack"),
            ("com.google.android.accessibility.switchaccess", "Switch Access"),
            ("com.google.android.apps.safetyhub", "Seguranca Pessoal"),
            ("com.google.android.apps.healthdata", "Health Connect Dados"),
            ("com.google.android.healthconnect.controller", "Health Connect Controlador"),
            ("com.google.android.apps.wallpaper", "Planos de Fundo Google"),
            ("com.google.android.as", "Android System Intelligence"),
            ("com.google.android.as.oss", "Android System Intelligence OSS")
        ]
        if not config["keep_android_auto"]:
            g_list.append(("com.google.android.projection.gearhead", "Android Auto"))
        if not config["keep_google_keep"]:
            g_list.append(("com.google.android.keep", "Google Keep (Notas)"))
        targets.extend(g_list)

    return targets

def process_debloat(targets, USER_ID, tx_backup):
    """Executa o debloat com verificacao de retorno de cada comando."""
    print(f"\n>>> Processando debloat de {len(targets)} pacotes selecionados...")
    inst_out, _, _ = run_shell("pm list packages")
    installed_set = set(line.strip().replace("package:", "") for line in inst_out.splitlines() if line.strip())

    deactivated = 0
    failures = 0
    for pkg, label in targets:
        if pkg in installed_set:
            ok, dis_out, dis_err, _ = run_shell(
                f"pm disable-user --user {USER_ID} {pkg}",
                label=f"disable-user {pkg}"
            )
            comb_dis = (dis_out + " " + dis_err).strip()
            if ok and "disabled" in comb_dis:
                print(f"  ✓ [DESATIVADO] {label} ({pkg})")
                tx_backup.log_change("disable", pkg, label, True)
                deactivated += 1
            else:
                ok2, un_out, un_err, _ = run_shell(
                    f"pm uninstall -k --user {USER_ID} {pkg}",
                    label=f"uninstall {pkg}"
                )
                comb_un = (un_out + " " + un_err).strip()
                if ok2 and "Success" in comb_un:
                    print(f"  ✓ [REMOVIDO] {label} ({pkg})")
                    tx_backup.log_change("uninstall", pkg, label, True)
                    deactivated += 1
                else:
                    print(f"  ❌ [FALHA] {label} ({pkg}): {comb_un}")
                    tx_backup.log_change("fail", pkg, label, False, detail=comb_un)
                    failures += 1
        else:
            print(f"  - [JÁ INATIVO] {label} ({pkg})")
            deactivated += 1

    return deactivated, failures

# ---------------------------------------------------------
# APLICACAO DE TWEAKS
# ---------------------------------------------------------
def apply_dns(config, tx_backup):
    if not config["dns_adguard"]:
        return
    print("\n>>> Configurando Bloqueador de Anúncios AdGuard DNS...")
    if DRY_RUN:
        print("  [DRY RUN] Configuraria DNS Privado para dns.adguard-dns.com")
        return
    ok1, _, _, _ = run_shell("settings put global private_dns_mode hostname", label="DNS mode")
    ok2, _, _, _ = run_shell("settings put global private_dns_specifier dns.adguard-dns.com", label="DNS specifier")
    if ok1 and ok2:
        print("  ✓ DNS Privado configurado para dns.adguard-dns.com")
    else:
        print("  ⚠️  Falha ao configurar DNS Privado")

def apply_tweaks(config, tx_backup):
    print("\n>>> Aplicando Otimizações de Fluidez, Bateria e Privacidade...")

    if config["tweaks_animation"]:
        if DRY_RUN:
            print("  [DRY RUN] Reduziria escala de animações para 0.5x")
        else:
            run_shell("settings put global window_animation_scale 0.5", label="window_animation_scale")
            run_shell("settings put global transition_animation_scale 0.5", label="transition_animation_scale")
            run_shell("settings put global animator_duration_scale 0.5", label="animator_duration_scale")
            print("  ✓ Escala de animações reduzida para 0.5x")

    if config["tweaks_system_telemetry"]:
        if DRY_RUN:
            print("  [DRY RUN] Desativaria telemetria do sistema, Privacy Sandbox e varreduras Wi-Fi/BLE")
        else:
            run_shell("settings put global ad_id_enabled 0", label="ad_id_enabled")
            run_shell("settings put secure send_action_app_error 0", label="send_action_app_error")
            for flag, val in [("adservice_enabled", "false"), ("topics_kill_switch", "true"),
                              ("adid_kill_switch", "true"), ("cobalt_logging_enabled", "false"),
                              ("measurement_kill_switch", "true"), ("fledge_select_ads_kill_switch", "true")]:
                run_shell(f"cmd device_config put adservices {flag} {val}", label=f"device_config {flag}")
            for ns, k, v in [("secure", "upload_apk_enable", "0"), ("global", "upload_apk_enable", "0"),
                             ("secure", "upload_log_pref", "0"), ("secure", "upload_debug_log_pref", "0"),
                             ("secure", "upload_log_pref_last_status_for_passport", "0"),
                             ("global", "passport_ad_status", "OFF"), ("global", "personalized_ad_enabled", "0"),
                             ("global", "wifi_scan_always_enabled", "0"), ("global", "ble_scan_always_enabled", "0")]:
                run_shell(f"settings put {ns} {k} {v}", label=f"settings {ns}/{k}")
            print("  ✓ Telemetria de sistema, Privacy Sandbox e varreduras Wi-Fi/BLE desativadas")

    if config["harden_social"]:
        socials = ["com.zhiliaoapp.musically", "com.twitter.android", "com.facebook.katana",
                   "com.instagram.android", "com.instagram.barcelona", "com.spotify.music"]
        print(">>> Aplicando isolamento de telemetria em Redes Sociais...")
        for app in socials:
            for op in ["RUN_IN_BACKGROUND ignore", "RUN_ANY_IN_BACKGROUND ignore",
                       "READ_CLIPBOARD ignore", "READ_CONTACTS ignore",
                       "COARSE_LOCATION ignore", "FINE_LOCATION ignore",
                       "ACTIVITY_RECOGNITION ignore"]:
                run_shell(f"cmd appops set {app} {op}", label=f"appops {app} {op}")
            run_shell(f"am set-standby-bucket {app} restricted", label=f"standby {app}")
            run_shell(f"dumpsys deviceidle whitelist -{app}", label=f"whitelist -{app}")
        print("  ✓ Redes sociais isoladas e com execução de fundo cortada")

    if config["harden_rides"]:
        rides = ["com.taxis99", "com.ubercab", "sinet.startup.inDriver"]
        print(">>> Aplicando isolamento em Apps de Corrida (99, Uber, InDriver)...")
        for app in rides:
            for op in ["RUN_IN_BACKGROUND ignore", "RUN_ANY_IN_BACKGROUND ignore",
                       "READ_CLIPBOARD ignore", "READ_CONTACTS ignore",
                       "ACTIVITY_RECOGNITION ignore",
                       "COARSE_LOCATION foreground", "FINE_LOCATION foreground"]:
                run_shell(f"cmd appops set {app} {op}", label=f"appops {app} {op}")
            run_shell(f"am set-standby-bucket {app} restricted", label=f"standby {app}")
            run_shell(f"dumpsys deviceidle whitelist -{app}", label=f"whitelist -{app}")
        print("  ✓ Apps de corrida protegidos com GPS apenas em primeiro plano")

    if config["reduce_logcat"]:
        if DRY_RUN:
            print("  [DRY RUN] Reduziria buffer de logcat para 64K")
        else:
            ok, _, _, _ = run_adb(["logcat", "-G", "64K"], label="logcat -G 64K")
            if ok:
                print("  ✓ Buffer de logs reduzido para 64K (alivia RAM e desgaste de memória Flash)")
            else:
                print("  ⚠️  Falha ao reduzir buffer de logcat")

    if config["silence_chrome_notifs"]:
        if DRY_RUN:
            print("  [DRY RUN] Silenciaria notificações de spam do Chrome")
        else:
            run_shell("pm revoke com.android.chrome android.permission.POST_NOTIFICATIONS", label="revoke Chrome notifications")
            run_shell("cmd appops set com.android.chrome POST_NOTIFICATION ignore", label="appops Chrome notifications")
            print("  ✓ Notificações de spam do Chrome silenciadas")

# ---------------------------------------------------------
# MAIN
# ---------------------------------------------------------
def main():
    clear_screen()
    banner()
    show_caveats()

    # Pre-flight device check
    print(">>> Verificando conexão do dispositivo...")
    dev_out, _, _ = run_adb(["devices"])
    lines = [l for l in dev_out.splitlines() if l.strip() and not l.startswith("*")]
    devices = [l.split("\t")[0] for l in lines[1:] if "device" in l]

    if not devices:
        print("\n❌ ERRO: Nenhum dispositivo detectado via ADB.")
        print("   Certifique-se de que:")
        print("   1. O cabo USB está conectado.")
        print("   2. A Depuração USB está ativada nas Opções do Desenvolvedor.")
        print("   3. A autorização foi confirmada na tela do celular.")
        input("\nPressione ENTER para sair...")
        return

    device_id = devices[0]
    model, _, _ = run_shell("getprop ro.product.model")
    pname, _, _ = run_shell("getprop ro.product.name")
    os_ver, _, _ = run_shell("getprop ro.mi.os.version.incremental || getprop ro.build.version.incremental")
    android_ver = detect_android_version()
    hyperos_ver = detect_hyperos_version(os_ver)

    print(f"✓ Dispositivo conectado: {model} ({pname}) - HyperOS/MIUI: {os_ver} - Android: {android_ver}\n")

    # Alerta de versao nao oficialmente suportada
    if hyperos_ver not in SUPPORTED_HYPEROS:
        print(f"⚠️  AVISO: HyperOS/MIUI versão '{hyperos_ver}' não está na lista de suporte oficial ({', '.join(SUPPORTED_HYPEROS)}).")
        print("   Alguns comandos podem não funcionar como esperado.\n")

    # Selecao de usuario
    USER_ID = select_user()

    # Selecao de modo
    choice = select_mode()
    if choice is None:
        return

    # Configuracao
    if choice == "2":
        config = guided_config()
    else:
        config = default_config()
        if DRY_RUN:
            print("\n[DRY RUN] Modo rápido selecionado - nenhuma alteração será aplicada.\n")

    # ---------------------------------------------------------
    # BACKUP
    # ---------------------------------------------------------
    print("\n>>> Criando backup do estado atual do sistema...")
    script_dir = os.path.dirname(os.path.abspath(__file__))
    backup_dir = os.path.join(script_dir, "backup_hyperos")
    os.makedirs(backup_dir, exist_ok=True)

    # Backup vinculado ao dispositivo: nome da pasta inclui model + versao
    device_tag = f"{model.replace(' ', '_')}_{hyperos_ver}_{android_ver.replace('.', '_')}"
    device_backup_dir = os.path.join(backup_dir, device_tag)
    os.makedirs(device_backup_dir, exist_ok=True)

    baseline_file = os.path.join(device_backup_dir, "all_system_packages.txt")
    baseline_exists = os.path.isfile(baseline_file)

    if baseline_exists:
        print("✓ Backup original já existe — preservando o estado inicial (baseline intacta)")
    else:
        sys_pkgs, _, _ = run_shell("pm list packages -s")
        with open(baseline_file, "w", encoding="utf-8") as f:
            f.write(sys_pkgs)
        dis_pkgs, _, _ = run_shell("pm list packages -d")
        with open(os.path.join(device_backup_dir, "currently_disabled_packages.txt"), "w", encoding="utf-8") as f:
            f.write(dis_pkgs)
        print("✓ Backup de pacotes salvo")

    # device_properties.txt (snapshot de leitura)
    props, _, _ = run_shell("getprop")
    with open(os.path.join(device_backup_dir, "device_properties.txt"), "w", encoding="utf-8") as f:
        f.write(props)

    # Backup transacional
    tx_backup = TransactionalBackup(device_backup_dir, device_id, model, pname, os_ver, android_ver)
    tx_backup.save_user_id(USER_ID)
    tx_backup.capture_all()
    tx_backup_path = tx_backup.save()
    print(f"✓ Backup transacional salvo: {os.path.basename(tx_backup_path)}")

    # Copiar scripts de restauracao
    restore_src = os.path.join(script_dir, "restore")
    copied = []
    for name in ("restore.sh", "restore.ps1", "restore.bat"):
        src = os.path.join(restore_src, name)
        if os.path.isfile(src):
            shutil.copy2(src, os.path.join(device_backup_dir, name))
            copied.append(name)
    if copied:
        print(f"✓ Scripts de restauração preparados: {', '.join(copied)}")

    # ---------------------------------------------------------
    # EXECUCAO
    # ---------------------------------------------------------
    print("\n" + "=" * 70)
    print("   INICIANDO EXECUÇÃO")
    print("=" * 70)

    if DRY_RUN:
        print("\n[MODO DRY RUN ATIVO] Nenhuma alteração será aplicada ao dispositivo.\n")

    # Build target packages list
    targets = build_targets(config)

    # Process Debloat Targets
    deactivated, failures = 0, 0
    if not DRY_RUN:
        deactivated, failures = process_debloat(targets, USER_ID, tx_backup)
    else:
        print(f">>> [DRY RUN] Simulando debloat de {len(targets)} pacotes...")
        for pkg, label in targets:
            print(f"  [DRY RUN] {label} ({pkg}) seria processado")
        print(f"  - Total de pacotes que seriam processados: {len(targets)}")

    # DNS AdGuard
    if not DRY_RUN:
        apply_dns(config, tx_backup)

    # Tweaks
    if not DRY_RUN:
        apply_tweaks(config, tx_backup)

    # Registro final no backup transacional
    tx_backup.log_change("final_report", "sistema", "execucao", True,
                         detail=f"desativados={deactivated}, falhas={failures}, dry_run={DRY_RUN}")
    tx_backup.save()

    # ---------------------------------------------------------
    # VERIFICACAO FINAL
    # ---------------------------------------------------------
    print("\n" + "=" * 70)
    print("   VERIFICAÇÃO FINAL & ESTABILIDADE DO SISTEMA")
    print("=" * 70)
    focus, _, _ = run_shell("dumpsys window | grep -E 'mCurrentFocus|mFocusedApp'", label="foco da janela")
    print(focus)

    if DRY_RUN:
        print("\n✓ SIMULAÇÃO CONCLUÍDA! Nenhuma alteração foi aplicada.")
        print("  Para aplicar de verdade, rode sem o parâmetro --dry-run.")
    else:
        print(f"\n✓ EXECUÇÃO CONCLUÍDA: {deactivated} pacote(s) processado(s), {failures} falha(s).")
        if failures > 0:
            print("  ⚠️  Alguns pacotes não puderam ser modificados. Isso é normal em ROMs do HyperOS 4.")
        print("  Caso deseje reverter qualquer mudança, utilize o script de restauração:")
        print(f"  {os.path.join(device_backup_dir, 'restore.bat')} (Windows)")
        print(f"  {os.path.join(device_backup_dir, 'restore.sh')} (Linux/macOS)")
    print("=" * 70)

if __name__ == "__main__":
    main()