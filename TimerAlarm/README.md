# Garmin Countdown Buzzer – Connect IQ App

A simple countdown timer that fires a **2-second vibration** when time is up.

---

## Features
- Set any duration from 0:00 up to 99:59 (mm:ss)
- Toggle between editing minutes and seconds
- Progress arc drawn on the watch face while running
- Full-intensity vibration for exactly 2 seconds on completion
- Works on any device that supports Vibration (`Attention.vibrate`)

---

## Button Controls

| State   | Button     | Action                        |
|---------|------------|-------------------------------|
| Setup   | UP         | +1 to selected field          |
| Setup   | DOWN       | −1 to selected field          |
| Setup   | MENU       | Toggle minutes ↔ seconds      |
| Setup   | SELECT     | Start countdown               |
| Running | BACK       | Cancel, return to Setup       |
| Done    | Any key    | Reset to Setup                |

---

## How to Build & Install

### Prerequisites
1. Install the **Garmin Connect IQ SDK** from  
   https://developer.garmin.com/connect-iq/sdk/
2. Install **Visual Studio Code** + the **Monkey C** extension (recommended), or use the SDK CLI.

### Build with VS Code
1. Open this folder in VS Code.
2. Press **F5** (or "Run → Start Debugging") to launch the simulator.
3. Select your target device when prompted.

### Generate a Developer Key
Building (and sideloading) requires a Connect IQ developer key. Each developer
generates their own — keys are personal, not per-project, and **must never be
committed to source control**. Treat the `.der` like an SSH private key.

Generate one with OpenSSL (Linux/macOS, or Git Bash / WSL on Windows):
```bash
mkdir -p devkey
openssl genrsa -out devkey/developer_key.pem 4096
openssl pkcs8 -topk8 -inform PEM -outform DER \
  -in  devkey/developer_key.pem \
  -out devkey/developer_key.der \
  -nocrypt
```
The Monkey C compiler consumes the `.der` form. Back the file up somewhere
private (password manager, encrypted backup); if you lose it, any apps you
publish to the Connect IQ Store will need a new identity.

The repo's `.gitignore` already excludes `devkey/`.

### Build with the SDK CLI
```bash
# From the project root directory:
monkeyc \
  -f manifest.xml \
  -o TimerAlarm.prg \
  -y /path/to/your/developer_key.der \
  -d fenix7    # replace with your device
```

### Sideload to Watch
1. Enable **Developer Mode** in Garmin Connect settings.
2. Connect your watch via USB.
3. Copy the generated `.prg` file to `GARMIN/APPS/` on the watch.

---

## Adding Your Device
Open `manifest.xml` and add a `<iq:product id="..."/>` line.  
Full device list: https://developer.garmin.com/connect-iq/compatible-devices/

---

## Notes
- The `Vibration` permission is declared in `manifest.xml`; devices without a vibration motor will skip the alert silently.
- Tick resolution is 250 ms – display is accurate to the second.
- App does **not** run in the background. Keep the app open until the timer fires.
