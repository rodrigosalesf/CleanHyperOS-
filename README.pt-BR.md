# 🚀 CleanHyperOS

> 🌐 **Idioma:** **Português (BR)** · [English](README.md)

> **Otimizador, Debloater e Proteção de Privacidade em 1 Clique para celulares Xiaomi, Redmi e POCO (HyperOS & MIUI).**
> Deixe seu celular mais rápido, sem anúncios do sistema, livre de aplicativos inúteis de fábrica (bloatware) e com muito mais bateria — sem precisar de root!
>
> ✅ **Compatível com MIUI 13/14, HyperOS 1.0, 2.0, 3.0 e 4.0 (Android 17)**

---

## 🤖 Quer que uma IA execute por você? (Sem burocracia)

Não quer instalar nada nem digitar comandos? Você pode pedir para uma IA fazer tudo por você. Basta copiar o prompt abaixo e colar na IA de sua preferência (**Claude**, **ChatGPT / Codex**, **OpenCode** ou qualquer outra):

```
📱 Quero otimizar meu celular Xiaomi / Redmi / POCO com o CleanHyperOS.
O projeto está em: https://github.com/rodrigosalesf/CleanHyperOSDebloater

Por favor, faça o seguinte passo a passo para mim:
1. Baixe o projeto (ZIP ou git clone).
2. Extraia/entre na pasta.
3. Verifique se Python 3 e ADB estão instalados (se não estiver, instale).
4. Conecte meu celular Android via USB com Depuração USB ativada.
5. Rode: python3 run_clean_hyperos.py --dry-run   (para simular primeiro)
6. Se tudo estiver ok, rode: python3 run_clean_hyperos.py --auto
7. Mostre o resultado final e me avise se algo falhar.
```

A IA vai ler o código do repositório e executar cada etapa para você, sem que você precise tocar no terminal.

---

## 📱 Sobre a Compatibilidade de Versões

O CleanHyperOS suporta **todas as versões abaixo**. A versão do seu aparelho é detectada automaticamente ao conectar o celular:

| Versão | Android | Status |
|--------|---------|--------|
| **MIUI 13 / 14** | 12 / 13 | ✅ Suporte total |
| **HyperOS 1.0** | 13 | ✅ Suporte total |
| **HyperOS 2.0** | 14 | ✅ Suporte total |
| **HyperOS 3.0** | 15 | ✅ Suporte total |
| **HyperOS 4.0** | 17 | ✅ Suporte inicial (alguns comandos podem ser rejeitados pelo Android 17 — use o Modo Dry Run `--dry-run` para simular antes de aplicar) |

Se a versão do seu aparelho não estiver na lista acima, o script exibe um aviso mas **continua funcionando** com a mesma arquitetura ADB.

[![Download ZIP](https://img.shields.io/badge/Download-Baixar%20Vers%C3%A3o%20Pronta%20(ZIP)-success?style=for-the-badge&logo=windows)](https://github.com/rodrigosalesf/CleanHyperOSDebloater/archive/refs/heads/main.zip)
[![Releases](https://img.shields.io/github/v/release/rodrigosalesf/CleanHyperOSDebloater?style=for-the-badge&logo=github&label=release)](https://github.com/rodrigosalesf/CleanHyperOSDebloater/releases)

[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20HyperOS%20%7C%20MIUI-orange.svg)](https://www.mi.com)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![ADB Safe](https://img.shields.io/badge/Root-N%C3%A3o%20Necess%C3%A1rio-success.svg)](#-seguran%C3%A7a)
[![CI](https://github.com/rodrigosalesf/CleanHyperOSDebloater/actions/workflows/ci.yml/badge.svg)](https://github.com/rodrigosalesf/CleanHyperOSDebloater/actions/workflows/ci.yml)
[![Python](https://img.shields.io/badge/Python-Auto--Instalado-brightgreen.svg)](https://www.python.org/)

---

## 🎯 Guia Rápido para o Usuário Comum (3 Passos)

Não entende de programação? Não se preocupe! O **CleanHyperOS** foi feito para você só dar dois cliques e esperar a mágica acontecer:

### 📥 1. Baixar o Projeto
* Clique no botão verde acima ou [**Clique Aqui para Baixar o ZIP**](https://github.com/rodrigosalesf/CleanHyperOSDebloater/archive/refs/heads/main.zip).
* Extraia a pasta baixada em qualquer lugar do seu computador (por exemplo, na Área de Trabalho ou Downloads).

### 🔌 2. Conectar o Celular no PC
1. No seu Xiaomi, abra **Configurações** > **Sobre o telefone**.
2. Toque 7 vezes seguidas em **Versão do HyperOS** (ou Versão da MIUI) até aparecer: *"Você agora é um desenvolvedor!"*.
3. Volte para a tela inicial das Configurações, vá em **Configurações adicionais** > **Opções do desenvolvedor**.
4. Ative a opção **Depuração USB**.
5. Conecte o cabo USB do celular no computador. Quando aparecer uma mensagem na tela do aparelho, marque a caixinha **"Sempre permitir a partir deste computador"** e confirme.

### ⚡ 3. Rodar a Otimização
* Entre na pasta que você extraiu e dê **duplo clique no arquivo `run.bat`** (Windows) ou **`run.command`** (macOS).
* **Pronto!** O inicializador cuida de tudo:
  - Se seu computador não tiver o Python ou o ADB, ele instala automaticamente via **winget** (Windows) ou **Homebrew** (macOS, quando disponível).
  - Na tela, você escolhe se quer o **Modo Rápido [1]** (faz tudo sozinho em segundos) ou o **Modo Guiado [2]** (pergunta o que você quer manter).
  - Um backup de segurança é criado antes de qualquer ação. Se um dia quiser reverter, basta rodar o restaurador gerado!

---

## 📖 O que é o CleanHyperOS?

O **CleanHyperOS** é uma ferramenta completa e automatizada via **ADB (Android Debug Bridge)** desenvolvida para transformar a experiência em dispositivos Xiaomi:
- Elimina anúncios do sistema, rastreadores e serviços ocultos de telemetria.
- Remove mais de 80 aplicativos redundantes e bloatwares (Xiaomi e Google).
- Isola o consumo em segundo plano de redes sociais (TikTok, X, Instagram, Facebook) e apps de corrida (Uber, 99, inDriver).
- Configura bloqueio de anúncios a nível de rede (AdGuard Private DNS).
- Aumenta a autonomia de bateria, reduz uso de memória RAM e preserva a vida útil da memória flash interna.
- **100% Reversível:** Gera scripts automáticos de restauração antes de qualquer alteração.

---

## ✨ Recursos Principais

* 🛡️ **Zero Root & Zero Risco de Bootloop:** Opera estritamente no espaço de usuário do Android (`pm disable-user` e `pm uninstall -k --user 0`). Componentes vitais do sistema (Security Center, PowerKeeper, Câmera nativa de alta resolução, Play Store) são rigidamente blindados.
* ⚡ **Dois Modos de Execução:**
  1. **Modo Rápido (Sem Intervenção):** Aplica o perfil completo recomendado em uma única passagem.
  2. **Modo Guiado (Com Intervenção):** Interface interativa que pergunta categoria por categoria o que você deseja manter (Temas, Relógio, Android Auto, etc.).
* 🔒 **Supressão Total de Telemetria:**
  * **Xiaomi:** Desativa serviços silenciosos de ativação de chip por SMS (`simactivate`), `misightservice`, `audiomonitor`, telemetria de operadora e diagnósticos.
  * **Google:** Desativa o Privacy Sandbox do Android (Topics API, AdServices, Cobalt logging), upload silencioso de APKs pelo Play Protect e o Bem-Estar Digital.
  * **Meta & Redes Sociais:** Desativa os serviços de instalação silenciosa do Facebook e isola processos de fundo do TikTok, X/Twitter, Instagram, Threads e Spotify.
* 🚗 **GPS Inteligente para Apps de Corrida:** Uber, 99 e inDriver têm sua localização travada para funcionar **apenas enquanto o aplicativo está em primeiro plano** (permitindo pedir corridas normalmente, mas cortando qualquer rastreamento quando fechados).
* 🌐 **Bloqueio de Anúncios Nativo:** Ativa o DNS Privado com DNS-over-TLS (`dns.adguard-dns.com`), bloqueando anúncios em navegadores e apps sem precisar de aplicativos VPN adicionais.
* 💨 **Fluidez e Longevidade:** Reduz as escalas de animação para `0.5x` e diminui o buffer do Logcat para `64K`, poupando ciclos de escrita na memória Flash (UFS).

---

## ⚠️ Ressalvas Importantes Antes de Usar

Antes de rodar a ferramenta em qualquer aparelho, fique atento:

1. ⏰ **Relógio & Despertador:**
   O script remove o relógio da Xiaomi por padrão. Certifique-se de ter o **Google Relógio** (ou outro app de despertador) instalado no aparelho.
2. 🚗 **Android Auto:**
   Se você conecta o celular na central multimídia do seu carro, escolha o **Modo Guiado** e opte por **MANTER** o Android Auto.
3. 🎨 **App de Temas Xiaomi:**
   Se você gosta de baixar papéis de parede, fontes e temas personalizados pela loja da Xiaomi, opte por manter o aplicativo de Temas.
4. 📱 **ROMs Importadas da China (China ROM):**
   Aparelhos com ROM chinesa pura usam o app de SMS da Xiaomi. Em aparelhos com ROM Global ou Europeia (vendidos no Brasil e internacionalmente), o padrão já é o Google Mensagens (100% seguro).

5. 🔴 **HyperOS 4 / Android 17:**
   Esta versão possui suporte inicial ao HyperOS 4. Alguns comandos de debloat podem ser rejeitados pela ROM com o erro *"only root can delete system app for a particular user"*. Isso é uma restrição do próprio Android 17, não do script. Recomendamos usar o **Modo Dry Run** (`--dry-run`) para simular antes de aplicar, e o **Modo Guiado** para revisar cada pacote.

6. ⚠️ **Nenhum script garante "risco zero" de bootloop:**
   Operar sem root reduz o risco, mas não o elimina. Sempre revise o backup e o script de restauração antes de prosseguir.

---

## 🛠️ Pré-requisitos & Instalação Automática

> [!TIP]
> **Zero Dificuldade no Windows:** Você não precisa se preocupar em instalar nada manualmente. O inicializador `run.bat` detecta automaticamente se o **Python** ou o **ADB** estão faltando e os instala pelo **winget** (ferramenta oficial da Microsoft), exibindo o código do pacote na tela. Ele **não** baixa nem executa instaladores silenciosamente — veja [falsos positivos de antivírus](#-o-antivírus--smartscreen-acusou-de-vírus--é-falso-positivo).

### Requisitos Gerais:
1. **Computador:** Windows 10/11, Linux ou macOS.
   - *Windows (Manual via terminal, se desejar):*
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
2. **Cabo USB** para conectar o smartphone ao PC.
3. **Depuração USB ativada no celular:**
   * Vá em **Configurações** > **Sobre o telefone** e toque repetidamente em **Versão do HyperOS / MIUI** até virar um desenvolvedor.
   * Volte, vá em **Configurações Adicionais** > **Opções do desenvolvedor**.
   * Ative a opção **Depuração USB** (e se disponível, *Depuração USB (Configurações de Segurança)*).
   * Conecte o cabo ao PC e, na tela do celular, marque **"Sempre permitir a partir deste computador"** e confirme.

---

## 🚀 Como Executar

### No Windows (1 Clique - 100% Automático):
Basta dar **duplo clique** no arquivo:
```cmd
run.bat
```
*(Ele verifica o ambiente, instala as dependências necessárias se faltarem e abre a tela de escolha de modo).*

### No macOS (1 Clique):
Basta dar **duplo clique** no arquivo:
```bash
run.command
```
*(Ele verifica Python 3 e ADB, instala dependências ausentes via Homebrew se disponível e abre a tela de escolha de modo. Se o Gatekeeper do macOS bloquear, clique com botão direito → **Abrir** → **Abrir**.)*

### Via Terminal (Windows / Linux / macOS):
Abra o terminal na pasta do projeto e execute:
```bash
python run_clean_hyperos.py
```

*Para rodar direto no modo rápido sem perguntas via linha de comando:*
```bash
python run_clean_hyperos.py --auto
```

*Para escolher qual usuário otimizar (útil para o **Segundo Espaço**, usuário `10`):*
```bash
python run_clean_hyperos.py --user 10
# ou forma curta:
python run_clean_hyperos.py -u 10
```
Se não informar, o script pergunta interativamente qual usuário usar (o padrão é `0`, o usuário principal). O usuário alvo é salvo no `backup_hyperos/<dispositivo>/target_user.txt` para que a restauração desfaça as alterações no mesmo usuário.

*Para simular sem aplicar nenhuma alteração (Modo Dry Run):*
```bash
python run_clean_hyperos.py --dry-run
```
Útil para revisar o que seria modificado antes de executar de verdade, especialmente no **HyperOS 4**.

*Combinando parâmetros:*
```bash
python run_clean_hyperos.py --auto --user 10 --dry-run
```

---

## 🔄 Como Reverter (Rollback / Restauração)

Sempre que a ferramenta é executada, ela cria automaticamente uma pasta dentro de `backup_hyperos/` vinculada ao seu aparelho (ex: `backup_hyperos/Garnet_Global_4.0_17/`) com:
* `all_system_packages.txt` — lista de pacotes de sistema antes da otimização.
* `currently_disabled_packages.txt` — o que **já estava desativado** antes (nunca é reativado por engano).
* `device_properties.txt` — todas as propriedades do aparelho.
* `target_user.txt` — usuário alvo da otimização (0 = principal, 10 = Segundo Espaço, etc.).
* `transactional_backup.json` — **backup transacional** com os valores originais de DNS, animações, telemetria, appops, standby bucket e outras configurações modificadas. Permite um **rollback exato**, restaurando cada valor ao estado original.
* `restore.sh` / `restore.ps1` / `restore.bat` — cópias dos restauradores, que vêm do diretório [`restore/`](restore/) do repositório.

O restaurador **só desfaz o que a ferramenta mexeu**: reativa e reinstala pacotes no mesmo usuário alvo, e devolve DNS, animações, telemetria, appops e notificações aos **valores originais capturados antes da execução**.

Para desfazer as alterações:
* **No Windows:** dê duplo clique em `backup_hyperos\<dispositivo>\restore.bat` (ou passe o usuário: `restore.bat 10`).
* **No Linux / macOS:** `chmod +x backup_hyperos/<dispositivo>/restore.sh && ./backup_hyperos/<dispositivo>/restore.sh` (ou `./restore.sh 10`).
* Depois, **reinicie o celular**.

> Os scripts também ficam no repositório em [`restore/`](restore/), então você pode inspecioná-los **antes** de rodar qualquer coisa.

---

## 🛡️ O antivírus / SmartScreen acusou de vírus — é falso positivo?

**Não é vírus.** Esses alertas aparecem por motivos previsíveis em ferramentas de ADB de terceiros:

1. **Script não assinado digitalmente.** Nenhum projeto open source gratuito tem certificado de assinatura code-signing (custa centenas de dólares/ano). Windows Defender, SmartScreen, Chrome Safe Browsing e o próprio GitHub classificam *qualquer* arquivo `.bat`/`.zip` baixado da internet como "não confiável".
2. **Nome heurístico genérico.** Termos como "Clean", "Optimizer", "HyperOS" ou "Auto" em scripts que mexem em `pm uninstall` fazem o motor heurístico classificar como *Trojan:Script/Wacatac* ou *PUA:Win32* — a mesma categoria dada a qualquer debloater (ADB Clean, Universal Android Debloater, etc.).
3. **Arquivos `.bat`/`.sh` por natureza.** Qualquer lote que chama `adb`, `pm` ou `settings put` dispara heurística, independentemente do conteúdo.

### O que o script faz de verdade (transparência)

O `run_clean_hyperos.py` **não** contém downloads, payloads, ofuscção ou conexões de rede. Ele só executa, via `adb`, comandos documentados do Android:

| Tipo | Comandos usados |
|---|---|
| Backup (leitura) | `adb shell pm list packages -s/-d`, `adb shell getprop` |
| Detecção de versão | `getprop ro.mi.os.version.incremental`, `getprop ro.build.version.release` |
| Desativar app | `adb shell pm disable-user --user <ID> <pkg>` (ID padrão: `0`; Segundo Espaço: `10`) |
| Remover app | `adb shell pm uninstall -k --user <ID> <pkg>` (reversível com `pm install-existing --user <ID>`) |
| Ajustes | `adb shell settings put/delete`, `adb shell cmd device_config` |
| Isolamento | `adb shell cmd appops set`, `adb shell am set-standby-bucket` |
| Restauração | `adb shell pm enable --user <ID>`, `adb shell pm install-existing --user <ID>` |
| Simulação | Parâmetro `--dry-run` (nenhuma alteração aplicada) |

O `run.bat` **só** verifica se Python/ADB existem e, se faltarem, instala via **winget** (ferramenta oficial da Microsoft) mostrando o código do pacote na tela — ele **não** baixa nem executa instaladores silenciosamente.

### Como rodar mesmo assim (Windows)

**SmartScreen** (tela azul "Windows protegeu o computador"):
1. Clique em **Mais informações**.
2. Clique em **Executar assim mesmo**.

**Antivírus bloqueou o arquivo:**
* Clique com botão direito no arquivo → **Propriedades** → marque **Desbloquear** → OK → rode de novo. (Ou, no PowerShell: `Unblock-File .\run.bat`)
* Se o Defender remover o arquivo, vá em **Segurança do Windows → Proteção contra vírus → Allow an app through history** e restaure-o.

**Quiser eliminar o aviso permanentemente** (opcional, só se confiar no projeto): adicione uma exclusão em *Segurança do Windows → Proteção contra vírus → Exclusões* para a pasta extraída. Recomendado: rode primeiro o [`restore/restore.sh`](restore/restore.sh) em modo de inspeção e leia o código — são ~400 linhas.

### macOS / Linux

O macOS pode dizer *"não pode ser aberto porque não é de um desenvolvedor identificado"* (Gatekeeper). Solução: clique com botão direito no arquivo → **Abrir** → **Abrir**. Ou no terminal:
```bash
xattr -d com.apple.quarantine run.command run_clean_hyperos.py
```
No Linux, basta `chmod +x`.

### Denunciar o falso positivo

Se quiser ajudar a "limpar" o nome do projeto, você pode reportar em:
* **Microsoft:** [submit.microsoft.com/](https://www.microsoft.com/en-us/wdsi/filesubmission) (selecione "This file is not malware").
* **VirusTotal:** abra [virustotal.com](https://www.virustotal.com) e use a opção de disputa de detecção em cada resultado.


---

## 🔐 Segurança

* **Zero root:** o script opera estritamente no espaço do usuário Android — `pm disable-user`, `pm uninstall -k --user <ID>` e `settings put`. Nenhuma partição, bootloader ou imagem do sistema é tocada. Você não precisa (nem deve) de root.
* **⚠️ Nenhum script garante "risco zero" de bootloop:** operar sem root reduz o risco, mas não o elimina. Sempre revise o backup e o script de restauração antes de prosseguir.
* **Suporte a HyperOS 4 / Android 17:** detecção automática da versão. Alguns comandos de debloat podem ser rejeitados pelo Android 17 com o erro *"only root can delete system app for a particular user"*. Use o Modo Dry Run (`--dry-run`) para simular antes de aplicar.
* **Zero requisições de rede:** auditoria com captura de conexões a cada 50 ms durante uma execução completa — o `python3` abriu **0 sockets**. Os imports são apenas `subprocess`, `os`, `shutil`, `sys`, `json`, `re` e `datetime`: nenhum módulo de rede. Um job de CI valida isso a cada push.
* **100% auditável:** código Python sem download, sem ofuscação e sem payload. O `run.bat` apenas verifica se Python/ADB existem e, se faltarem, instala via `winget` exibindo o código do pacote na tela.
* **100% reversível com backup transacional:** [`restore/`](restore/) versionado no repositório + `transactional_backup.json` gravado a cada execução, vinculado ao dispositivo, contendo os valores originais de todas as configurações modificadas.
* **Backup vinculado ao dispositivo:** cada execução cria uma subpasta em `backup_hyperos/` identificada pelo modelo + versão do HyperOS + Android, evitando restauração incorreta após troca de aparelho ou atualização de ROM.
* **Componentes essenciais preservados:** Security Center, PowerKeeper, Câmera, Play Store e o app de Mensagens da ROM Global nunca entram na lista de alvos.
* Avisa o antivírus? É quase certo que seja [falso positivo](#-o-antivírus--smartscreen-acusou-de-vírus--é-falso-positivo) — a seção explica por quê e como resolver.

---

## 📂 Estrutura do Repositório

```text
CleanHyperOS/
├── run_clean_hyperos.py   # Script principal com interface interativa e automação
├── run.bat                # Launcher de 1 clique para Windows (só verifica Python/ADB)
├── run.command            # Launcher de 1 clique para macOS (só verifica Python 3/ADB)
├── restore/               # Scripts de reversão versionados no repositório
│   ├── restore.sh         #   Restauração para macOS / Linux
│   ├── restore.ps1        #   Restauração para Windows (PowerShell)
│   └── restore.bat        #   Wrapper para duplo clique no Windows
├── script.md              # Manual técnico completo e prompt de referência
├── README.md              # Documentação oficial (English)
├── README.pt-BR.md        # Documentação em Português (BR)
├── assets/
│   ├── social-preview.png     # Banner Open Graph (1280×640) para links compartilhados
│   └── social-preview.html    # Fonte editável desse banner
├── LICENSE                # Licença MIT
└── .gitignore             # Arquivos ignorados pelo Git

Backup gerado a cada execução (não versionado):
backup_hyperos/
└── <Modelo>_<Regiao>_<HyperOS>_<Android>/   # Ex: Garnet_Global_4.0_17/
    ├── all_system_packages.txt          # Pacotes de sistema antes da otimização
    ├── currently_disabled_packages.txt  # O que já estava desativado antes
    ├── device_properties.txt            # Propriedades do aparelho
    ├── target_user.txt                  # Usuário alvo (0, 10, etc.)
    ├── transactional_backup.json        # Valores originais de todas as configurações modificadas
    └── restore.sh / restore.ps1 / restore.bat  # Cópias dos restauradores
```

---

## 🤝 Contribuições

Contribuições são muito bem-vindas! Se você encontrou novos pacotes de telemetria ou melhorias para o HyperOS:
1. Faça um Fork do projeto.
2. Crie uma branch para sua modificação (`git checkout -b feature/novo-recurso`).
3. Faça commit das suas alterações (`git commit -m 'Adiciona novo recurso'`).
4. Envie para o branch (`git push origin feature/novo-recurso`).
5. Abra um Pull Request.

---

## 📄 Licença

Distribuído sob a licença **MIT**. Consulte o arquivo [LICENSE](LICENSE) para obter mais informações.
