# Nand2Tetris на macOS

Откройте эту папку в Терминале и выполните

```sh
make setup
make simulator
```

`make setup` использует уже установленную Java 21 или ставит Eclipse Temurin 21 через Homebrew. Если Homebrew отсутствует, скрипт запускает его официальный установщик. При первой установке macOS может запросить пароль администратора. [Homebrew](https://brew.sh/) · [Temurin 21](https://formulae.brew.sh/cask/temurin%4021)

Если на чистом Mac команда `make` предлагает установить Xcode Command Line Tools, завершите установку и повторите `make setup`. Тот же скрипт можно запустить напрямую командой `/bin/sh scripts/setup.sh`.

Официальный архив Nand2Tetris 2.7 хранится в репозитории по пути `vendor/nand2tetris-2.7.zip`. `make setup` проверяет SHA-256 и распаковывает инструменты в `nand2tetris/tools/`, а файлы заданий — в `nand2tetris/projects/`. Повторный запуск сохраняет существующие задания. Для распаковки достаточно локальной копии репозитория. Подключение к интернету понадобится, если нужно установить Homebrew или Java. [Раздел Software курса](https://www.nand2tetris.org/software)
