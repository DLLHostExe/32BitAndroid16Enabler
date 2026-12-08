# 32BitEnabler for Android 16 (ARM32 Runtime & Zygote)

> **Note:** Both the code and this README are pure AI slop.

A **KernelSU** root module (built and tested on **Google Pixel 7 / `panther`**, Android 16) that restores native 32-bit app support (`armeabi-v7a` / `armeabi`).

## About & How It Was Made
This module was **100% vibecoded** using **Gemini** and **DeepSeek** purely as an experiment — to bring back the 32-bit userspace stripped by Google on modern Android 16 without rebuilding the ROM.

* Instead of globally overriding system APEX modules (which breaks `odrefresh`, 64-bit `SystemServer`, and Google Play system updates), the module spins up an isolated mount namespace (`unshare -m`) strictly for the 32-bit `zygote_secondary` process (`/system/bin/app_process32`).
* Inside this isolated namespace, the missing 32-bit runtime libraries and `boot.art` (`art`, `conscrypt`, `tethering`, `statsd`) are bind-mounted for 32-bit processes only, while the 64-bit system (`zygote64`) keeps running untouched on stock files.

## Compatibility
* **Tested on:** Google Pixel 7 (`panther`), Android 16 (`CP1A.260405.005`), KernelSU.
* **Other devices:** May work on other AOSP-based / GSI Android 16 ROMs if:
  1. The SoC and kernel support hardware AArch32 execution in EL0 (`CONFIG_COMPAT=y`, e.g., Tensor G2/G3, Snapdragon 8 Gen 1/2, Dimensity 9000–9200). Will **not** work on newer chips without hardware 32-bit support (such as Tensor G4 / Pixel 9+ or Snapdragon 8 Gen 3+).
  2. The ROM still includes `/system/bin/app_process32`, `/system/bin/linker`, `/system/lib/*.so`, and 32-bit GPU/HAL libraries in `/vendor/lib/`.
  3. Heavily modified OEM skins (One UI, HyperOS, etc.) may fail boot image checksums unless `boot.art` is regenerated against their `framework.jar`.
* **Root:** **KernelSU only** (relies on `initrc/`, `sepolicy.rule`, `u:r:ksu:s0` domain, and `/data/adb/ksu/bin/busybox`). Will **not** work on Magisk as-is.

## Installation
1. Download `32BitEnabler-Android16-KSU.zip` from **Releases** (or zip the contents of this repository).
2. Flash it in the KernelSU manager and reboot.
3. For legacy APKs targeting older SDKs, install via ADB:
   ```sh
   adb install --bypass-low-target-sdk-block --abi armeabi-v7a app.apk
   ```

## Disclaimer (AS-IS)
* This module is provided **"AS-IS"** — in the exact state I built it and got it working on my own **Pixel 7 (Android 16 + KernelSU)**.
* **No official support, device ports, or guarantees.** However, I will be adding my own tweaks and updates from time to time. Uploaded purely for fun for anyone who wants to mess around and experiment with it.
* **I take zero responsibility** for bootloops, bricked devices, lost data, broken OTA updates, or any other issues. Flash only if you know what you are doing and how to disable modules.

---

# 32BitEnabler для Android 16 (ARM32 Runtime & Zygote)

> **Примечание:** И сам модуль, и этот README — чистый нейрослоп.

Root-модуль для **KernelSU** (собрано и проверено на **Google Pixel 7 / `panther`**, Android 16), возвращающий нативную поддержку 32-битных приложений (`armeabi-v7a` / `armeabi`).

## Что это и как сделано
Модуль собран **на чистом вайбкодинге** с помощью **Gemini** и **DeepSeek** в качестве эксперимента — заставить работать вырезанный Google 32-битный userspace на свежем Android 16 без пересборки прошивки.

* Вместо глобальной подмены системных APEX-модулей (которая ломает `odrefresh`, 64-битный `SystemServer` и обновления Google Play), модуль поднимает изолированное mount-пространство (`unshare -m`) специально для 32-битного `zygote_secondary` (`/system/bin/app_process32`).
* Внутри этого изолированного пространства для 32-битного процесса подмонтированы недостающие 32-битные библиотеки и `boot.art` (`art`, `conscrypt`, `tethering`, `statsd`), а 64-битная система (`zygote64`) продолжает работать на чистом стоке.

## Совместимость
* **Проверено на:** Google Pixel 7 (`panther`), Android 16 (`CP1A.260405.005`), KernelSU.
* **Другие устройства:** Потенциально заведётся и на других AOSP/GSI-прошивках на базе Android 16, если выполнены три условия:
  1. Процессор и ядро поддерживают аппаратное выполнение 32-битного кода AArch32 в EL0 (`CONFIG_COMPAT=y` — Tensor G2/G3, Snapdragon 8 Gen 1/2, Dimensity 9000–9200 и т.д.). На новых чипах без аппаратного 32-бита (Tensor G4 / Pixel 9+, Snapdragon 8 Gen 3+) работать **не будет**.
  2. В прошивке остались `/system/bin/app_process32`, `/system/bin/linker`, базовые `/system/lib/*.so` и 32-битные графические библиотеки в `/vendor/lib/`.
  3. На сильно переписанных оболочках (One UI, HyperOS и др.) может потребоваться пересборка 32-битного `boot.art` под их `framework.jar`.
* **Root:** **Только KernelSU** (использует `initrc/`, `sepolicy.rule`, SELinux-домен `u:r:ksu:s0` и `/data/adb/ksu/bin/busybox`). На Magisk в текущем виде работать **не будет**.

## Установка
1. Скачать `32BitEnabler-Android16-KSU.zip` из раздела **Releases** (или заархивировать содержимое репозитория в ZIP).
2. Прошить через менеджер KernelSU и перезагрузить телефон.
3. Старые APK с низким `targetSdk` можно ставить через ADB:
   ```sh
   adb install --bypass-low-target-sdk-block --abi armeabi-v7a app.apk
   ```

## Отказ от ответственности (AS-IS)
* Модуль выложен **«как есть» (AS-IS)** — ровно в том виде, в каком он был собран и заработал у меня на **Pixel 7 (Android 16 + KernelSU)**.
* **Официальной поддержки, портов под другие устройства и гарантий не будет.** Но я буду добавлять свои изменения и правки время от времени. Выложено просто по фану — кому интересно поковыряться и поразвлекаться.
* **Автор не несёт никакой ответственности** за бутлупы, кирпичи, потерянные данные, сломанные обновления и любые другие последствия. Ставьте только если понимаете, что делаете, и знаете, как отключить модули.
