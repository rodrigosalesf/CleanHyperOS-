# 🚀 CleanHyperOS

> 🌐 **Language:** **English** · [Português (BR)](README.pt-BR.md)

> **One-click optimizer, debloater and privacy suite for Xiaomi, Redmi and POCO phones (HyperOS & MIUI).**
> Make your phone faster, free of system ads, rid of useless factory apps (bloatware) and with much longer battery life — **no root required!**
>
> ✅ **Compatible with MIUI 13/14, HyperOS 1.0, 2.0, 3.0 and 4.0 (Android 17)**

---

## 🤖 Want an AI to run it for you? (No hassle)

Don't want to install anything or type commands? You can ask an AI to do it all for you. Just copy the prompt below and paste it into your preferred AI (**Claude**, **ChatGPT / Codex**, **OpenCode** or any other):

```
📱 I want to optimize my Xiaomi / Redmi / POCO phone with CleanHyperOS.
The project is at: https://github.com/rodrigosalesf/CleanHyperOSDebloater

Please do the following step by step for me:
1. Download the project (ZIP or git clone).
2. Extract/enter the folder.
3. Check if Python 3 and ADB are installed (if not, install them).
4. Connect my Android phone via USB with USB Debugging enabled.
5. Run: python3 run_clean_hyperos.py --dry-run   (to simulate first)
6. If everything is OK, run: python3 run_clean_hyperos.py --auto
7. Show me the final result and let me know if anything fails.
```

The AI will read the repository code and execute each step for you, without you needing to touch the terminal.

---

## 📱 Version Compatibility

CleanHyperOS supports **all versions below**. Your device version is detected automatically when you connect the phone:

| Version | Android | Status |
|---------|---------|--------|
| **MIUI 13 / 14** | 12 / 13 | ✅ Full support |
| **HyperOS 1.0** | 13 | ✅ Full support |
| **HyperOS 2.0** | 14 | ✅ Full support |
| **HyperOS 3.0** | 15 | ✅ Full support |
| **HyperOS 4.0** | 17 | ✅ Initial support (some commands may be rejected by Android 17 — use Dry Run `--dry-run` to simulate before applying) |

If your device version is not on the list above, the script shows a warning but **continues working** with the same ADB architecture.

[![Download ZIP](https://img.shields.io/badge/Download-Get%20the%20Ready%20Made%20Version%20(ZIP)-success?style=for-the-badge&logo=windows)](https://github.com/rodrigosalesf/CleanHyperOSDebloater/archive/refs/heads/main.zip)
[![Releases](https://img.shields.io/github/v/release/rodrigosalesf/CleanHyperOSDebloater?style=for-the-badge&logo=github&label=release)](https://github.com/rodrigosalesf/CleanHyperOSDebloater/releases)

[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20HyperOS%20%7C%20MIUI-orange.svg)](https://www.mi.com)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![ADB Safe](https://img.shields.io/badge/Root-Not%20Required-success.svg)](#-security)
[![CI](https://github.com/rodrigosalesf/CleanHyperOSDebloater/actions/workflows/ci.yml/badge.svg)](https://github.com/rodrigosalesf/CleanHyperOSDebloater/actions/workflows/ci.yml)
[![Python](https://img.shields.io/badge/Python-Auto--Installed-brightgreen.svg)](https://www.python.org/)

---

## 🎯 Quick Start for Regular Users (3 Steps)

Not a programmer? No problem — **CleanHyperOS** was built so you can just double-click and watch the magic happen:

### 📥 1. Download the Project
* Click the green button above or [**Click Here to Download the ZIP**](https://github.com/rodrigosalesf/CleanHyperOSDebloater/archive/refs/heads/main.zip).
* Extract the folder anywhere on your computer (for example, Desktop or Downloads).

### 🔌 2. Connect the Phone to the PC
1. On your Xiaomi, open **Settings** > **About phone**.
2. Tap **HyperOS version** (or MIUI version) 7 times in a row until you see: *"You are now a developer!"*.
3. Go back to the main Settings screen, then **Additional settings** > **Developer options**.
4. Turn on **USB debugging**.
5. Plug the phone into the computer with a USB cable. When a message appears on the phone, tick **"Always allow from this computer"** and confirm.

### ⚡ 3. Run the Optimization
* Open the extracted folder and **double-click `run.bat`** (Windows) or **`run.command`** (macOS).
* **That's it!** The launcher takes care of everything:
  - If your computer is missing Python or ADB, it installs them automatically via **winget** (Windows) or **Homebrew** (macOS, when available).
  - You then choose **Quick Mode [1]** (does everything in seconds) or **Guided Mode [2]** (asks what you want to keep).
  - A safety backup is created before anything changes. If you ever want to undo it, just run the generated restore script!

---

## 📖 What is CleanHyperOS?

**CleanHyperOS** is a complete, automated **ADB (Android Debug Bridge)** tool built to transform the experience on Xiaomi devices:
- Eliminates system ads, trackers and hidden telemetry services.
- Removes more than 80 redundant apps and bloatware (Xiaomi and Google).
- Isolates background activity of social networks (TikTok, X, Instagram, Facebook) and ride-hailing apps (Uber, 99, inDriver).
- Sets up network-level ad blocking (AdGuard Private DNS).
- Increases battery life, reduces RAM usage and preserves the lifespan of the internal flash storage.
- **100% Reversible:** generates automatic restore scripts before any change.

---

## ✨ Key Features

* 🛡️ **Zero Root & Zero Bootloop Risk:** operates strictly in Android's user space (`pm disable-user` and `pm uninstall -k --user 0`). Vital system components (Security Center, PowerKeeper, native high-resolution Camera, Play Store) are strictly protected.
* ⚡ **Two Execution Modes:**
  1. **Quick Mode (hands-off):** applies the full recommended profile in a single pass.
  2. **Guided Mode (interactive):** asks category by category what you want to keep (Themes, Clock, Android Auto, etc.).
* 🔒 **Complete Telemetry Suppression:**
  * **Xiaomi:** disables silent SMS SIM-activation services (`simactivate`), `misightservice`, `audiomonitor`, carrier telemetry and diagnostics.
  * **Google:** disables Android's Privacy Sandbox (Topics API, AdServices, Cobalt logging), Play Protect's silent APK uploads and Digital Wellbeing.
  * **Meta & Social Networks:** disables Facebook's silent install services and isolates background processes of TikTok, X/Twitter, Instagram, Threads and Spotify.
* 🚗 **Smart GPS for Ride-Hailing Apps:** Uber, 99 and inDriver have their location locked to work **only while the app is in the foreground** (you can still order rides normally, but tracking is cut off once you close them).
* 🌐 **Native Ad Blocking:** enables Private DNS with DNS-over-TLS (`dns.adguard-dns.com`), blocking ads in browsers and apps without any extra VPN apps.
* 💨 **Smoothness & Longevity:** reduces animation scales to `0.5x` and shrinks the Logcat buffer to `64K`, saving write cycles on the flash storage (UFS).

---

## ⚠️ Important Caveats Before Using

Before running the tool on any device, keep these in mind:

1. ⏰ **Clock & Alarm:**
   The script removes the Xiaomi clock by default. Make sure you have **Google Clock** (or another alarm app) installed on the device.
2. 🚗 **Android Auto:**
   If you connect your phone to your car's head unit, choose **Guided Mode** and opt to **KEEP** Android Auto.
3. 🎨 **Xiaomi Themes App:**
   If you like downloading wallpapers, fonts and custom themes from the Xiaomi store, keep the Themes app.
4. 📱 **Imported China ROMs:**
   Devices running a pure Chinese ROM use Xiaomi's own SMS app. On Global/EEA ROMs (sold in Brazil and internationally), the default is already Google Messages (100% safe).

---

## 🛠️ Prerequisites & Automatic Installation

> [!TIP]
> **Zero hassle on Windows:** you don't need to install anything manually. The `run.bat` launcher automatically detects whether **Python** or **ADB** are missing and installs them via **winget** (Microsoft's official package manager), showing the package ID on screen. It does **not** download or silently execute installers — see [antivirus false positives](#-antivirus--smartscreen-flagged-it-as-a-virus--is-it-a-false-positive).

### General Requirements:
1. **Computer:** Windows 10/11, Linux or macOS.
   - *Windows (manual via terminal, if you prefer):*
     ```powershell
     winget install Python.Python.3.12
     winget install Google.PlatformTools --version 37.0.1
     ```
   - *Linux (Ubuntu/Debian):*
     ```bash
     sudo apt update && sudo apt install -y python3 adb
     ```
   - *macOS:*
     ```bash
     brew install python3 android-platform-tools
     ```
2. **USB cable** to connect the phone to the PC.
3. **USB debugging enabled on the phone:**
   * Go to **Settings** > **About phone** and tap repeatedly on **HyperOS / MIUI version** until you become a developer.
   * Go back, then **Additional settings** > **Developer options**.
   * Turn on **USB debugging** (and, if available, *USB debugging (Security settings)*).
   * Connect the cable to the PC and, on the phone screen, tick **"Always allow from this computer"** and confirm.

---

## 🚀 How to Run

### On Windows (1 Click - 100% Automatic):
Just **double-click** this file:
```cmd
run.bat
```
*(It checks the environment, installs any missing dependencies and opens the mode selection screen.)*

### On macOS (1 Click):
Just **double-click** this file:
```bash
run.command
```
*(It checks for Python 3 and ADB, installs any missing dependencies via Homebrew if available, and opens the mode selection screen. If macOS Gatekeeper blocks it, right-click → **Open** → **Open**.)*

### Via Terminal (Windows / Linux / macOS):
Open the terminal in the project folder and run:
```bash
python run_clean_hyperos.py
```

*To jump straight into quick mode with no questions asked:*
```bash
python run_clean_hyperos.py --auto
```

---

## 🔄 How to Roll Back (Restore)

Every time the tool runs, it automatically creates the `backup_hyperos/` folder containing:
* `all_system_packages.txt` — the list of system packages before the optimization.
* `currently_disabled_packages.txt` — what was **already disabled** beforehand (never re-enabled by mistake).
* `device_properties.txt` — all device properties.
* `restore.sh` / `restore.ps1` / `restore.bat` — copies of the restore scripts, which live in the [`restore/`](restore/) directory of the repository.

The restore script **only undoes what the tool changed**: it re-enables and reinstalls packages, and returns DNS, animations, telemetry, appops and notifications to their original values.

To undo the changes:
* **On Windows:** double-click `backup_hyperos\restore.bat`.
* **On Linux / macOS:** `chmod +x backup_hyperos/restore.sh && ./backup_hyperos/restore.sh`
* Then **restart your phone**.

> The scripts are also kept in the repository under [`restore/`](restore/), so you can inspect them **before** running anything.

---

## 🛡️ Antivirus / SmartScreen flagged it as a virus — is it a false positive?

**It is not a virus.** These warnings appear for predictable reasons in third-party ADB tools:

1. **The script is not digitally signed.** No free open-source project has a code-signing certificate (they cost hundreds of dollars per year). Windows Defender, SmartScreen, Chrome Safe Browsing and even GitHub classify *any* `.bat`/`.zip` downloaded from the internet as "untrusted".
2. **Generic heuristic names.** Words like "Clean", "Optimizer", "HyperOS" or "Auto" in scripts that call `pm uninstall` make the heuristic engine label them *Trojan:Script/Wacatac* or *PUA:Win32* — the same category given to any debloater (ADB Clean, Universal Android Debloater, etc.).
3. **`.bat`/`.sh` files by nature.** Any batch file calling `adb`, `pm` or `settings put` triggers heuristics, regardless of content.

### What the script actually does (transparency)

`run_clean_hyperos.py` contains **no** downloads, payloads, obfuscation or network connections. It only runs documented Android commands through `adb`:

| Type | Commands used |
|---|---|
| Backup (read-only) | `adb shell pm list packages -s/-d`, `adb shell getprop` |
| Disable an app | `adb shell pm disable-user --user 0 <pkg>` |
| Remove an app | `adb shell pm uninstall -k --user 0 <pkg>` (reversible with `pm install-existing`) |
| Settings | `adb shell settings put/delete`, `adb shell cmd device_config` |
| Isolation | `adb shell cmd appops set`, `adb shell am set-standby-bucket` |
| Restore | `adb shell pm enable`, `adb shell pm install-existing` |

`run.bat` **only** checks whether Python/ADB exist and, if missing, installs them via **winget** (Microsoft's official package manager) showing the package ID on screen — it does **not** download or silently execute installers.

### How to run it anyway (Windows)

**SmartScreen** (the blue "Windows protected your PC" screen):
1. Click **More info**.
2. Click **Run anyway**.

**Antivirus blocked the file:**
* Right-click the file → **Properties** → tick **Unblock** → OK → run it again. (Or, in PowerShell: `Unblock-File .\run.bat`)
* If Defender removed the file, go to **Windows Security → Virus & threat protection → Allow an app through history** and restore it.

**To remove the warning permanently** (optional, only if you trust the project): add an exclusion in *Windows Security → Virus & threat protection → Exclusions* for the extracted folder. Recommended: first run [`restore/restore.sh`](restore/restore.sh) in inspection mode and read the code — it's ~400 lines.

### macOS / Linux

macOS may say *"cannot be opened because it is from an unidentified developer"* (Gatekeeper). Fix: right-click the file → **Open** → **Open**. Or in the terminal:
```bash
xattr -d com.apple.quarantine run.command run_clean_hyperos.py
```
On Linux, just `chmod +x`.

### Reporting the false positive

If you'd like to help "clear" the project's name, you can report it at:
* **Microsoft:** [submit.microsoft.com/](https://www.microsoft.com/en-us/wdsi/filesubmission) (choose "This file is not malware").
* **VirusTotal:** open [virustotal.com](https://www.virustotal.com) and use the false positive dispute option on each detection.

---

## 🔐 Security

* **Zero root, zero bootloop risk:** the script operates strictly in user space — `pm disable-user`, `pm uninstall -k --user 0` and `settings put`. No partition, bootloader or system image is touched. You don't need (and shouldn't use) root.
* **Zero network requests:** audited by capturing connections every 50 ms during a full run — `python3` opened **0 sockets**. Imports are only `subprocess`, `os`, `shutil` and `sys`: no network module whatsoever. A CI job enforces this on every push.
* **100% auditable:** ~400 lines of Python with no downloads, no obfuscation and no payload. `run.bat` only checks for Python/ADB and, if missing, installs them via `winget` showing the package ID on screen.
* **100% reversible:** [`restore/`](restore/) versioned in the repository + a backup generated on every run in `backup_hyperos/`.
* **Essential components preserved:** Security Center, PowerKeeper, Camera, Play Store and the Global ROM Messages app never enter the target list.
* Antivirus warning? It is almost certainly a [false positive](#-antivirus--smartscreen-flagged-it-as-a-virus--is-it-a-false-positive) — the section above explains why and how to fix it.

---

## 📂 Repository Structure

```text
CleanHyperOS/
├── run_clean_hyperos.py   # Main script with interactive UI and automation
├── run.bat                # 1-click launcher for Windows (only checks Python/ADB)
├── run.command            # 1-click launcher for macOS (only checks Python 3/ADB)
├── restore/               # Versioned rollback scripts
│   ├── restore.sh         #   Restore for macOS / Linux
│   ├── restore.ps1        #   Restore for Windows (PowerShell)
│   └── restore.bat        #   Double-click wrapper for Windows
├── script.md              # Full technical manual and reference prompt
├── README.md              # Official documentation (English)
├── README.pt-BR.md        # Documentation in Portuguese (Brazil)
├── assets/
│   ├── social-preview.png     # Open Graph banner (1280×640) for shared links
│   └── social-preview.html    # Editable source of that banner
├── LICENSE                # MIT License
└── .gitignore             # Files ignored by Git

Backup generated on every run (not versioned):
backup_hyperos/
├── all_system_packages.txt          # System packages before optimization
├── currently_disabled_packages.txt  # What was already disabled
├── device_properties.txt            # Device properties
└── restore.sh / restore.ps1 / restore.bat  # Copies of the restore scripts
```

---

## 🤝 Contributions

Contributions are very welcome! If you found new telemetry packages or HyperOS improvements:
1. Fork the project.
2. Create a branch for your change (`git checkout -b feature/my-feature`).
3. Commit your changes (`git commit -m 'Add new feature'`).
4. Push to the branch (`git push origin feature/my-feature`).
5. Open a Pull Request.

---

## 📄 License

Distributed under the **MIT** license. See [LICENSE](LICENSE) for details.
