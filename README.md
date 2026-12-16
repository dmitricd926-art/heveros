# heverOS

Свой дистрибутив Linux на базе Debian: live-ISO с установщиком, брендингом и собственным apt-репозиторием.

- Исходники: https://github.com/dmitricd926-art/heveros
- Репозиторий пакетов: https://dmitricd926-art.github.io/heveros

**Статус: 0.1 «hever» (Alpha).** Собирается live-ISO с GNOME, Firefox и Calamares. Логотип — лиса, обои и схема оформления GNOME уже включены. Репозиторий пакетов публикуется в GitHub Pages.

## Что уже настроено

- База: Debian 13 «trixie», amd64, гибридный ISO (BIOS + UEFI)
- Live-система на live-boot/live-config, автовход пользователя `user`
- GNOME + GDM, Firefox ESR, сетевой менеджер
- Установщик Calamares из live-сессии
- Локали `ru_RU.UTF-8` + `en_US.UTF-8`, раскладки us/ru, часовой пояс Europe/Moscow
- Брендинг: логотип-лиса (SVG), обои, `/etc/os-release`, `/etc/lsb-release`, `/etc/issue`, hostname `heveros`, кодовое имя `hever`
- Пакет `heveros-branding`: логотип, обои и настройки GNOME (ставится в образ автоматически)
- Собственный apt-репозиторий на GitHub Pages (workflow «Publish apt repository»)

## Структура

```
heveros/
├── auto/config                          # параметры lb config (база, ISO, загрузка)
├── build.sh                             # локальная сборка
├── packages/
│   └── heveros-branding/                # deb-пакет брендинга
│       ├── DEBIAN/                      # control + postinst
│       └── usr/share/                   # логотип, обои, схема GNOME
├── config/
│   ├── package-lists/                   # списки пакетов
│   │   ├── base.list.chroot
│   │   ├── desktop.list.chroot
│   │   └── firmware.list.chroot
│   ├── hooks/live/
│   │   └── 0100-branding.hook.chroot    # os-release, hostname, issue
│   └── includes.chroot/etc/apt/sources.list.d/
│       └── heveros.list.disabled        # репозиторий heverOS (включается в CI)
├── .github/workflows/
│   ├── build-iso.yml                    # сборка ISO
│   └── repo.yml                         # сборка и публикация apt-репозитория
├── .gitignore
└── README.md
```

## Как собрать

live-build собирает ISO только на Linux (Debian/Ubuntu). На Windows есть три пути: GitHub Actions (рекомендуется), WSL2 или Docker. Нужно ~10–15 ГБ свободного места и 30–40 минут времени.

### Вариант 1. GitHub Actions — рекомендуется

1. Создайте репозиторий на GitHub и загрузите проект (Git for Windows / GitHub Desktop).
2. Actions → **Build ISO** → **Run workflow** (сборка также стартует на push в `main`).
3. Результат — артефакт `heveros-iso` с `heveros-0.1-hever-amd64.iso` и `SHA256SUMS`.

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
docker run --privileged --rm -it -v "${PWD}:/src:ro" -v "${PWD}/out:/out" debian:trixie bash -c "apt-get update && apt-get install -y live-build && cp -r /src /build && cd /build && sh build.sh && cp live-image-amd64.hybrid.iso /out/heveros-0.1-hever-amd64.iso"
```

### Проверка ISO

QEMU (Linux/WSL):

```bash
qemu-system-x86_64 -m 4096 -enable-kvm -cdrom live-image-amd64.hybrid.iso
```

Windows: VirtualBox/VMware — создайте VM и подключите ISO. Для флешки: Rufus (режим DD) или Ventoy.

Если иконки установщика нет на рабочем столе или в меню — запустите `sudo calamares` в терминале.

## Логотип и брендинг

| Что | Файл |
| --- | --- |
| Логотип-лиса (SVG) | `packages/heveros-branding/usr/share/pixmaps/heveros-logo.svg` |
| Иконка приложения | `packages/heveros-branding/usr/share/icons/hicolor/scalable/apps/heveros-logo.svg` |
| Обои (SVG) | `packages/heveros-branding/usr/share/backgrounds/heveros/heveros-wallpaper.svg` |
| Оформление GNOME (обои по умолчанию) | `packages/heveros-branding/usr/share/glib-2.0/schemas/99_heveros.gschema.override` |
| Название, версия, кодовое имя | `config/hooks/live/0100-branding.hook.chroot` |
| Название ISO, hostname, локали, раскладки | `auto/config` |
| Состав пакетов | `config/package-lists/*.list.chroot` |
| Имя файла ISO в CI | `.github/workflows/build-iso.yml` |

## Собственный apt-репозиторий

Как это работает:

- Пакеты лежат в `packages/<имя>/` (дерево `DEBIAN/control` + файлы).
- Workflow **Publish apt repository** собирает `.deb` через `dpkg-deb`, генерирует метаданные через `apt-ftparchive` и публикует их в ветку `gh-pages`.
- Адрес репозитория: `https://<username>.github.io/<repo>`.
- Включите Pages: **Settings → Pages → Deploy from a branch → `gh-pages` → `/ (root)`**. Для приватного репозитория нужен платный план.

Подключение в системе:

- При сборке ISO в GitHub Actions файл `config/includes.chroot/etc/apt/sources.list.d/heveros.list.disabled` автоматически превращается в `heveros.list` с правильным URL.
- Для локальной сборки скопируйте файл без `.disabled` и укажите URL вручную.
- Проверка в живой системе: `sudo apt update && apt install heveros-branding`.

Подпись репозитория (рекомендуется):

1. Сгенерируйте GPG-ключ: `gpg --full-generate-key`.
2. Экспортируйте приватный ключ: `gpg --export-secret-keys --armor <KEY_ID> > key.asc`.
3. Добавьте его в **Settings → Secrets and variables → Actions** как `HEVEROS_GPG_PRIVATE_KEY`.
4. Workflow подпишет `Release` и опубликует `heveros-archive-keyring.gpg`.
5. Замените `[trusted=yes]` на `signed-by=/usr/share/keyrings/heveros-archive-keyring.gpg` и добавьте ключ в образ.

## План развития

- **0.1 «hever» (сейчас)** — live-ISO, GNOME, Calamares, логотип-лиса, обои, кодовое имя, базовый apt-репозиторий.
- **0.2** — тема GRUB/Plymouth/Calamares, приветственное окно, подпись репозитория GPG-ключом.
- **0.3** — релизный процесс: версии, changelog, каналы stable/testing, автообновления, подпись ISO.
- **0.4** — сайт и документация, сообщество (форум/Matrix), багтрекер.
- **1.0** — политика поддержки и стабильный релиз.

## Правовые заметки

- Нельзя называть дистрибутив «Debian» — только «based on Debian», соблюдайте Debian trademark policy.
- GPL и другие лицензии требуют доступности исходников — держите репозиторий публичным.
- Проверьте, что имя heverOS, домен и соцсети свободны; домен лучше зарегистрировать заранее.
- Прошивки из `non-free-firmware` — проверяйте условия их распространения.

## Следующие шаги

1. Поставить Git, создать репозиторий на GitHub и запустить первую сборку.
2. Включить GitHub Pages и дождаться публикации репозитория.
3. Сгенерировать GPG-ключ для подписи репозитория и будущих ISO.
