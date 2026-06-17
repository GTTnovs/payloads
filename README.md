# DuckyScript Payloads

> **WARNING**: Only use these with explicit permission. For educational purposes only.
> The author is not legally responsible for misuse of these payloads.

## Project Structure

```
.
├── lib/                    # Shared reusable DuckyScript snippets
│   ├── open_run.dd         # Opens Windows Run dialog (Win+R)
│   ├── open_cmd.dd         # Opens CMD via Run dialog
│   └── open_powershell.dd  # Opens PowerShell via Run dialog
├── payloads/               # Individual payload scripts
│   ├── shutdown.dd         # Force shutdown with 60s timer
│   ├── wifi_dump.dd        # Dump WiFi credentials
│   ├── fake_bluescreen.dd  # Simulates BSOD by killing explorer
│   └── remote_shutdown_gui.dd  # Opens remote shutdown dialog
├── build.sh                # Assembles payloads from lib + payload logic
└── build/                  # Output directory (generated)
```

## Shared Utilities (`lib/`)

Common DuckyScript sequences are factored into reusable snippets in the `lib/` directory.
Each payload references the library snippet it depends on via a `REM --- ... (lib/xyz.dd) ---` comment.

| Utility | Description |
|---------|-------------|
| `lib/open_run.dd` | Opens Windows Run dialog and waits for it to be ready |
| `lib/open_cmd.dd` | Opens CMD via Run dialog and waits for prompt |
| `lib/open_powershell.dd` | Opens PowerShell via Run dialog and waits for prompt |

## Building Payloads

The build script resolves library references and outputs standalone `.dd` files:

```bash
# Build all payloads
./build.sh

# Build a specific payload
./build.sh shutdown.dd
```

Output is written to the `build/` directory.

## Adding a New Payload

1. Create a new `.dd` file in `payloads/`
2. Reference shared utilities with: `REM --- Description (lib/filename.dd) ---`
3. Add payload-specific commands after the library block
4. Run `./build.sh` to generate the standalone payload

## DuckyScript Syntax Convention

All payloads use **uppercase** DuckyScript commands for consistency:
- `DELAY` (not `delay`)
- `GUI` (not `windows`)
- `STRING` (not `string`)
- `ENTER`
- `REM` for comments
