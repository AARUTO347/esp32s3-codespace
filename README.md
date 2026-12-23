# ESP-IDF + OpenCode on GitHub Codespaces (Free Tier, Option A)

**Target board:** ESP32-S3-N16R8 (16 MB flash, 8 MB octal PSRAM) — `IDF_TARGET=esp32s3`.
**Option A:** uses the **default Codespaces Linux image** (base layer is free of storage charges) and installs a **single ESP-IDF target toolchain on demand** with EIM. No custom Docker image, no PlatformIO/Arduino CLI duplication, no prebuilds.

Account: `AARUTO347` (GitHub Free: 120 compute hours + 15 GB-month storage; 2-core = 2× multiplier → ~60 active hours/month; 12-hour max codespace lifetime).

## Layout

```
esp-codespace/
├── .devcontainer/devcontainer.json   # default image + 2 extensions + port 49374
├── .devcontainer/setup.sh            # EIM single-target install + OpenCode CLI
├── scripts/opencode-start.sh         # auth/CORS-configured OpenCode service + pair link
├── scripts/build.sh                  # idf.py build -j2 + artifact check
├── firmware/                         # minimal hello-world ESP-IDF project
└── .gitignore
```

## First run

1. Open this repo in a new Codespace (`gh codespace create -r AARUTO347/esp32s3-codespace --idle-timeout 15m`).
   - Suggested machine: **2-core** (lowest burn). Set idle timeout to 15–30 min in `github.com/settings` → Codespaces.
2. `postCreateCommand` runs `.devcontainer/setup.sh`: installs prerequisites, `eim-cli`, **one** ESP-IDF version/target, and OpenCode.
3. Defaults are preconfigured for **ESP32-S3-N16R8** (`IDF_TARGET=esp32s3`, `IDF_VERSION=v5.4.2`, 16 MB flash + 8 MB octal PSRAM in `firmware/sdkconfig.defaults`, 4 MB app / 11 MB SPIFFS in `firmware/partitions.csv`). To change chip later, edit `remoteEnv` in `.devcontainer/devcontainer.json`, then run `gh codespace rebuild`.
   - Supported targets: `esp32`, `esp32s2`, `esp32s3`, `esp32c3`, `esp32c6`, `esp32h2`, `esp32p4`.
   - Install only **one** target per codespace to protect the 15 GB-month quota.
4. Build: `./scripts/build.sh` (caps Ninja at `-j2`).

## Browser-to-hardware flashing (WebSerial)

Host browser must be **desktop Chromium** (Chrome/Edge/Brave/Opera). Safari/iOS and Firefox do not support Web Serial; Android OTG is unreliable.

1. Ensure `firmware/build/flasher_args.json` and `firmware/build/project_description.json` exist (`./scripts/build.sh` verifies).
2. In VS Code Web Command Palette: **ESP-IDF-Web Select serial port**.
   - If auto-install didn't activate it, manually install `espressif.esp-idf-web` in the Web extension context.
3. Run **ESP-IDF-Web Flash and Monitor** (or Flash / Monitor separately).
4. Flash baud: `idfWeb.flashBaudRate` (start `460800`; drop to `115200` if flaky). Monitor baud comes from `project_description.json` (`monitor_baud`).

**Board notes:**
- **ESP32-S3 / C3 native USB Serial/JTAG:** no UART driver needed; hold `BOOT` while plugging in if auto-reset fails.
- **Classic ESP32 (CP210x / CH340):** install host OS driver; use a data-capable USB cable (charge-only cables fail silently).
- **DTR/RTS auto-reset failure:** manually hold `BOOT` + tap `RESET`, then run **ESP-IDF-Web Disconnect serial port** and reselect.

## OpenCode Web UI

There is no `opencode web` command in current OpenCode. Use the shared service + `opencode pair`:

```bash
OPENCODE_PASSWORD='<long-random-secret>' ./scripts/opencode-start.sh
# optional: expose via OpenTunnel relay instead of Codespaces forwarding
OPENCODE_PASSWORD='<long-random-secret>' ./scripts/opencode-start.sh --remote
```

- Open the printed one-time link (5-minute expiry, signs in a 400-day cookie). Basic-auth username is always `opencode`; CORS does **not** bypass auth.
- Keep Codespaces port `49374` visibility **private**.
- Sessions live in `~/.local/share/opencode/opencode.db` (overridden via `OPENCODE_DB` into `.opencode-data/`, gitignored). Persist on codespace stop/start; export sessions before deleting.
- Diagnostics: `opencode service status`, `opencode api get /api/info`, `tail -f ~/.local/share/opencode/log/opencode.log`.
- Optional TUI in a Codespace terminal: `opencode --server http://127.0.0.1:49374`.

## Free-tier guards

- Stop the codespace when done: `gh codespace stop`; delete unused codespaces. Deleting stops storage accrual (month's figure is cumulative).
- No prebuild configurations — they consume storage even with no active codespace.
- `idf.py fullclean` / remove `firmware/build` and `.espressif` when switching targets.
- Check usage at `github.com/settings/billing` → Codespaces (90%/100% alerts available).

## Verify

```bash
devcontainer-info                       # should show Definition ID: universal (free base)
eim list                                # exactly one installed version
./scripts/build.sh                      # flasher_args.json + project_description.json OK
opencode api get /api/info              # healthy OpenCode service
```
