# heverOS

Свой дистрибутив Linux на базе Debian 13 «trixie»: live-ISO с установщиком, фирменным оформлением с лисой и собственным apt-репозиторием.

- Исходники: https://github.com/dmitricd926-art/heveros
- Репозиторий пакетов: https://dmitricd926-art.github.io/heveros

**Статус: 0.2 «hever» (Alpha).** Live-ISO (BIOS + UEFI) с тремя рабочими столами — GNOME (по умолчанию), KDE Plasma и XFCE, единым менеджером входа GDM3, установщиком Calamares и брендингом на всех этапах: загрузка, вход, установка, рабочий стол и терминал. Репозиторий пакетов публикуется в ветку `gh-pages` (GitHub Pages).

## Что входит в сборку

- **База:** Debian 13 «trixie», amd64, гибридный ISO (BIOS + UEFI), live-boot/live-config, автовход пользователя `user` на Live-носителе
- **Рабочие столы (выбор на экране входа GDM3):**
  - GNOME — по умолчанию: тёмная схема, фирменные обои, GNOME Software (Flatpak + fwupd)
  - KDE Plasma 6 — тема оформления `org.heveros.desktop` (Breeze Dark + акценты heverOS), фирменные обои, фирменный экран загрузки, Discover, Dolphin, Konsole, Kate, Ark, Gwenview, Okular, KCalc, KDE Connect
  - XFCE — фирменные обои (автоустановка при входе), Thunar, xfce4-goodies, xfce4-notifyd, xfce4-power-manager
- **Единственный display manager — GDM3.** Пакеты `sddm`, `lightdm` и другие DM заблокированы apt-пином на время сборки (`config/includes.chroot_before_packages/etc/apt/preferences.d/heveros-no-extra-dm`), а hook удаляет пин из готовой системы.
- **Установщик Calamares** (модуль `calamares-settings-debian`) с собственным брендингом heverOS: логотип, приветственный экран и слайд-шоу на русском
- **Приложения:** Firefox ESR (+ русская локализация), LibreOffice (+ ru-локализация, проверка орфографии), VLC, mpv, Flatpak (Flathub подключён), кодеки (ffmpeg, GStreamer), GParted, Timeshift, btop, fastfetch; утилиты Blueman, CUPS, ufw/gufw, 7zip, архиваторы, граф. диски и т. п.
- **Локали:** `ru_RU.UTF-8` + `en_US.UTF-8`, раскладки `us,ru`, часовой пояс `Europe/Moscow`
- **Загрузка:** фирменный GRUB-сплэш live-ISO (`config/bootloaders/splash.svg` → `splash.png`, 800×600), фирменное меню GRUB, тема Plymouth `heveros` на базе скриптовой темы (анимированный логотип-лиса, тёмный фон, диалог пароля и прогресс-бар) с пересборкой initramfs
- **Установленная система:** GRUB-тема `heveros` (обои-фон, шрифты DejaVu Sans, генерируются в hook и postinst) с fallback на встроенный Unifont, `/etc/default/grub.d/99-heveros-theme.cfg`, Plymouth `heveros` (Calamares передаёт `plymouth_theme: heveros`)
- **Экран входа GDM3:** фирменный логотип и обои через `/etc/gdm3/greeter.dconf-defaults` + `generate-config` (компиляция dconf для greeter)
- **Терминал:** fastfetch с ASCII-лисой в цветах heverOS в интерактивных оболочках (`/etc/bash.bashrc`, `/etc/profile.d/99-heveros-fetch.sh`), команда `heveros-fetch`, `/etc/motd`; отключается переменной `HEVEROS_NO_FETCH=1`
- **Приветственное окно** `heveros-welcome` (zenity, русский язык): автозапуск на Live-образе в GNOME/KDE/XFCE, кнопка запуска установки Calamares (в XFCE сам поднимает polkit-агент `lxpolkit`), на установленной системе молчит при автозапуске и показывает информацию о системе из меню
- **Брендинг:** логотип-лиса (SVG + PNG 16…512, pixmaps 256), обои 1920×1080 и 3840×2160 (PNG), `/etc/os-release`, `/etc/lsb-release`, `/etc/issue`, hostname `heveros`, кодовое имя `hever`
- **Пакет `heveros-branding`** (0.2.0, архитектура all): все ассеты, конфиги и скрипты брендинга; собирается локально в `build.sh` и в CI, ставится в образ автоматически через `config/packages.chroot`
- **Собственный apt-репозиторий** heverOS на GitHub Pages (workflow «Publish apt repository»)

## Что нового в 0.2 «hever»

- KDE Plasma и XFCE в дополнение к GNOME; GDM3 остаётся единственным менеджером входа
- Брендинг Calamares, Plymouth, GRUB (live и установленная система), GDM3, KDE Look-and-Feel, XFCE
- Приветственное окно `heveros-welcome`, fastfetch с лисой, MOTD
- Расширенный набор приложений и кодеков (LibreOffice, VLC, GStreamer, Flatpak/Flathub, шрифты Noto/JetBrains Mono и др.)
- Фикс live-build: пин apt перенесён в `config/includes.chroot_before_packages`, include-файлы — в `config/includes.chroot_after_packages`

## Структура

```
heveros/
├── auto/config                                # параметры lb config (база, ISO, загрузка)
├── build.sh                                   # локальная сборка + сборка локального deb
├── packages/
│   └── heveros-branding/                      # deb-пакет брендинга (0.2.0, all)
│       ├── DEBIAN/                            # control + postinst
│       ├── etc/                               # apt sources, autostart, calamares, fastfetch, kdeglobals, motd, profile.d, grub.d, plymouth-конфиг
│       └── usr/                               # bin (heveros-*), share (логотипы, обои, GDM defaults, GRUB/Plymouth темы, KDE LNF, Calamares branding, Flatpak remote)
├── config/
│   ├── bootloaders/
│   │   ├── splash.svg                         # live-сплэш (GRUB 800×600, syslinux 640×480)
│   │   └── grub-pc/live-theme/theme.txt       # фирменная GRUB-тема live-меню
│   ├── hooks/live/
│   │   └── 0100-branding.hook.chroot          # os-release, GDM, Calamares, Plymouth, GRUB, KDE, fastfetch, кэши
│   ├── includes.chroot_before_packages/
│   │   └── etc/apt/preferences.d/heveros-no-extra-dm   # запрет sddm/lightdm при установке пакетов
│   ├── includes.chroot_after_packages/
│   │   └── etc/apt/sources.list.d/heveros.list.disabled # репозиторий heverOS (включается в CI)
│   ├── package-lists/
│   │   ├── base.list.chroot                   # live-boot, network-manager, консольные утилиты
│   │   ├── desktop.list.chroot                # GNOME, KDE Plasma, XFCE, GDM3, Firefox, Calamares
│   │   ├── features.list.chroot               # LibreOffice, мультимедиа, шрифты, Flatpak, утилиты, Plymouth, GRUB
│   │   └── firmware.list.chroot               # прошивки (non-free-firmware)
│   └── packages.chroot/                       # staging локального heveros-branding_*.deb (генерируется)
├── .github/workflows/
│   ├── build-iso.yml                          # сборка ISO и артефакт heveros-iso
│   └── repo.yml                               # сборка deb и публикация apt-репозитория
├── .gitattributes
└── README.md
```

## Как собрать

live-build собирает ISO только на Linux (Debian/Ubuntu). На Windows есть три пути: GitHub Actions (рекомендуется), WSL2 или Docker. Нужно ~15–20 ГБ свободного места и 30–60 минут времени.

### Вариант 1. GitHub Actions — рекомендуется

1. Загрузите проект в репозиторий GitHub (ветка `main`).
2. Actions → **Build ISO** → **Run workflow** (сборка также стартует на push в `main`).
3. Результат — артефакт `heveros-iso` с `heveros-0.2-hever-amd64.iso` и `SHA256SUMS`.

Workflow «Publish apt repository» запускается при изменении `packages/**` и публикует `heveros-branding_0.2.0_all.deb` и метаданные в ветку `gh-pages`.

### Вариант 2. WSL2 локально

В PowerShell:

```powershell
wsl --install -d Debian
```

Затем в Debian:

```bash
sudo apt update && sudo apt install -y live-build
cp -r "/mnt/c/Users/дима/Documents/Проект по умолчанию/heveros" ~/heveros
cd ~/heveros && sh build.sh
```

Важно: собирайте из домашнего каталога WSL (ext4), а не прямо с `/mnt/c` — на NTFS не работают права на исполнение файлов, и live-build может спотыкаться.

### Вариант 3. Docker Desktop (PowerShell, из папки heveros)

```powershell
docker run --privileged --rm -it -v "${PWD}:/src:ro" -v "${PWD}/out:/out" debian:trixie bash -c "apt-get update && apt-get install -y live-build && cp -r /src /build && cd /build && sh build.sh && cp live-image-amd64.hybrid.iso /out/heveros-0.2-hever-amd64.iso"
```

### Проверка ISO

QEMU (Linux/WSL):

```bash
qemu-system-x86_64 -m 4096 -enable-kvm -cdrom live-image-amd64.hybrid.iso
```

Windows: VirtualBox/VMware — создайте VM и подключите ISO. Для флешки: Rufus (режим DD) или Ventoy.

Если иконки установщика нет на рабочем столе или в меню — запустите `heveros-welcome`, `sudo calamares` или `/usr/bin/calamares-install-debian` в терминале.

## Брендинг: что где лежит

| Что | Файл |
| --- | --- |
| Логотип-лиса (SVG-источник) | `packages/heveros-branding/usr/share/icons/hicolor/scalable/apps/heveros-logo.svg` |
| Логотип-лиса (pixmaps SVG) | `packages/heveros-branding/usr/share/pixmaps/heveros-logo.svg` |
| Обои (SVG-источник) | `packages/heveros-branding/usr/share/backgrounds/heveros/heveros-wallpaper.svg` |
| Логотипы PNG | `usr/share/heveros/logo-256.png`, `logo-512.png`, `usr/share/pixmaps/heveros-logo.png`, hicolor 16…512 |
| Обои PNG | `usr/share/backgrounds/heveros/heveros-wallpaper-{1920x1080,3840x2160}.png` |
| Оформление GNOME (тёмная тема, обои) | `usr/share/glib-2.0/schemas/99_heveros.gschema.override` |
| GDM3 (логотип, обои) | `usr/share/heveros/branding/gdm-greeter.dconf-defaults` → hook копирует в `/etc/gdm3/greeter.dconf-defaults` |
| KDE Look-and-Feel `org.heveros.desktop` | `usr/share/plasma/look-and-feel/org.heveros.desktop/` (metadata.json, contents/defaults, splash/Splash.qml, layouts, logout, osd, systemdialog, previews) |
| KDE обои | `usr/share/wallpapers/heveros/` (metadata.json, contents/images/3840x2160.png, 1920x1080.png) |
| KDE по умолчанию | `etc/xdg/kdeglobals` (`LookAndFeelPackage=org.heveros.desktop`) |
| XFCE обои | `etc/xdg/autostart/heveros-xfce-branding.desktop` → `usr/bin/heveros-xfce-branding` |
| XFCE polkit-агент | `etc/xdg/autostart/heveros-xfce-polkit.desktop` (`OnlyShowIn=XFCE`) |
| Calamares | `etc/calamares/branding/heveros/` (branding.desc, show.qml, logo.png, welcome.png, slide1.png, slide2.png), `etc/calamares/modules/plymouthcfg.conf`; hook меняет `branding: heveros` в settings.conf |
| Plymouth | `usr/share/plymouth/themes/heveros/` (heveros.plymouth, heveros.script, heveros-logo.png + png темы script) |
| GRUB (установленная система) | `usr/share/grub/themes/heveros/` (theme.txt, background.png; шрифты .pf2 генерируются), `etc/default/grub.d/99-heveros-theme.cfg` |
| GRUB live-меню и сплэш | `config/bootloaders/grub-pc/live-theme/theme.txt`, `config/bootloaders/splash.svg` |
| Приветственное окно | `usr/bin/heveros-welcome`, `usr/share/applications/heveros-welcome.desktop`, `etc/xdg/autostart/heveros-welcome.desktop` |
| fastfetch / терминал | `etc/fastfetch/config.jsonc`, `usr/share/heveros/ascii-fox.txt`, `usr/bin/heveros-fetch`, `etc/profile.d/99-heveros-fetch.sh`, `etc/motd` |
| Название, версия, кодовое имя | `config/hooks/live/0100-branding.hook.chroot` |
| Название ISO, hostname, локали, раскладки | `auto/config` |
| Имя файла ISO в CI | `.github/workflows/build-iso.yml` |
| Версия deb-пакета | `packages/heveros-branding/DEBIAN/control`, `build.sh`, `.github/workflows/repo.yml` |

## Собственный apt-репозиторий

Как это работает:

- Пакеты лежат в `packages/<имя>/` (дерево `DEBIAN/control` + файлы).
- Workflow **Publish apt repository** собирает `.deb` через `dpkg-deb`, генерирует метаданные через `apt-ftparchive` и публикует их в ветку `gh-pages`.
- Адрес репозитория: `https://<username>.github.io/<repo>`.
- Включите Pages: **Settings → Pages → Deploy from a branch → `gh-pages` → `/ (root)`**. Для приватного репозитория нужен платный план.

Подключение в системе:

- При сборке ISO в GitHub Actions файл `config/includes.chroot_after_packages/etc/apt/sources.list.d/heveros.list.disabled` автоматически превращается в `heveros.list` с правильным URL и попадает в образ (включение репозитория не влияет на установку пакетов при сборке — она идёт из Debian и локального `config/packages.chroot`).
- Для локальной сборки скопируйте файл без `.disabled` и укажите URL вручную.
- Проверка в живой системе: `sudo apt update && sudo apt install heveros-branding`.

Подпись репозитория (рекомендуется):

1. Сгенерируйте GPG-ключ: `gpg --full-generate-key`.
2. Экспортируйте приватный ключ: `gpg --export-secret-keys --armor <KEY_ID> > key.asc`.
3. Добавьте его в **Settings → Secrets and variables → Actions** как `HEVEROS_GPG_PRIVATE_KEY`.
4. Workflow подпишет `Release` и опубликует `heveros-archive-keyring.gpg`.
5. Замените `[trusted=yes]` на `signed-by=/usr/share/keyrings/heveros-archive-keyring.gpg` и добавьте ключ в образ.

## План развития

- **0.1 «hever»** — live-ISO, GNOME, Calamares, логотип-лиса, обои, кодовое имя, базовый apt-репозиторий. ✅
- **0.2 «hever» (сейчас)** — KDE Plasma и XFCE, GDM3 как единственный DM, темы GRUB/Plymouth/GDM/KDE/XFCE, брендинг Calamares, приветственное окно, fastfetch с лисой, расширенный набор приложений. ✅
- **0.3** — релизный процесс: версии, changelog, каналы stable/testing, автообновления, подпись ISO.
- **0.4** — сайт и документация, сообщество (форум/Matrix), багтрекер.
- **1.0** — политика поддержки и стабильный релиз.

## Правовые заметки

- Нельзя называть дистрибутив «Debian» — только «based on Debian», соблюдайте Debian trademark policy.
- GPL и другие лицензии требуют доступности исходников — держите репозиторий публичным.
- Проверьте, что имя heverOS, домен и соцсети свободны; домен лучше зарегистрировать заранее.
- Прошивки из `non-free-firmware` — проверяйте условия их распространения.

## Следующие шаги

1. Запушить изменения 0.2 и дождаться успешной сборки ISO и публикации репозитория.
2. Скачать артефакт `heveros-iso`, проверить SHA256 и загрузиться в QEMU/VirtualBox (BIOS и UEFI): сплэш, меню GRUB, Plymouth, GDM, три рабочих стола, Calamares, fastfetch.
3. Сгенерировать GPG-ключ для подписи репозитория и будущих ISO.
