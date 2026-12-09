# Micro820 Starter Project

A small [nautilus](https://github.com/joyautomation/nautilus) project that runs PLC logic on your computer and drives an Allen-Bradley **Micro820** (2080-LC20-20QBB) over **Modbus TCP**.

The Micro820 acts as remote I/O. nautilus is the Modbus client: every scan it reads the Micro820's digital and analog inputs, runs the ladder logic in `main.ld` and the Structured Text in `analog.st`, and writes the results back to the Micro820's outputs. A web dashboard shows live values.

```
 ┌──────────────────────┐   Modbus TCP (port 502)   ┌──────────────────────────┐
 │  Your computer       │ ◀───────────────────────▶ │  Micro820 @ 192.168.1.2  │
 │  naut run .          │   reads DI / AI           │  ProgMapModbus copies     │
 │  main.ld, analog.st  │   writes DO / AO          │  Modbus points ⇄ I/O      │
 │  dashboard :8080     │                           │  terminals                │
 └──────────────────────┘                           └──────────────────────────┘
```

You can also run the whole project with **no PLC** on nautilus's in-memory driver, which is how the acceptance tests run.

---

## 1. Install Go

nautilus ships as a ready-made binary, so Go is optional. You need Go only if you want to build nautilus from source (option B in step 2) or work on nautilus itself. nautilus needs **Go 1.24 or newer**.

**macOS** (with [Homebrew](https://brew.sh)):

```sh
brew install go
```

**Linux** (amd64; for arm64 use `linux-arm64`):

```sh
curl -fsSL -o go.tar.gz https://go.dev/dl/$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1).linux-amd64.tar.gz
sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf go.tar.gz && rm go.tar.gz
echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.profile
source ~/.profile
```

**Windows**: download and run the `.msi` installer from <https://go.dev/dl/>, then open a new terminal.

Check the install:

```sh
go version        # should print go1.24 or newer
```

---

## 2. Install nautilus

The command is **`naut`** (not `nautilus`).

### Option A: download a release binary (recommended)

**macOS** (use `darwin_arm64` for Apple Silicon or `darwin_amd64` for Intel):

```sh
v=$(curl -fsSL https://api.github.com/repos/joyautomation/nautilus/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
curl -fsSL -o naut.tar.gz "https://github.com/joyautomation/nautilus/releases/download/$v/nautilus_${v#v}_darwin_arm64.tar.gz"
tar xzf naut.tar.gz naut && rm naut.tar.gz
sudo mv naut /usr/local/bin/
```

If you downloaded the archive in a browser and macOS refuses to run it, clear the quarantine flag once:
`xattr -d com.apple.quarantine /usr/local/bin/naut`

**Linux** (`linux_amd64` or `linux_arm64`):

```sh
v=$(curl -fsSL https://api.github.com/repos/joyautomation/nautilus/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
curl -fsSL -o naut.tar.gz "https://github.com/joyautomation/nautilus/releases/download/$v/nautilus_${v#v}_linux_amd64.tar.gz"
tar xzf naut.tar.gz naut && rm naut.tar.gz
sudo install naut /usr/local/bin/naut
```

**Windows** (PowerShell; `windows_amd64` or `windows_arm64`):

```powershell
$v = (Invoke-RestMethod https://api.github.com/repos/joyautomation/nautilus/releases/latest).tag_name
Invoke-WebRequest "https://github.com/joyautomation/nautilus/releases/download/$v/nautilus_$($v.TrimStart('v'))_windows_amd64.zip" -OutFile nautilus.zip
Expand-Archive nautilus.zip -DestinationPath "$env:LOCALAPPDATA\nautilus" -Force
[Environment]::SetEnvironmentVariable("Path", "$env:LOCALAPPDATA\nautilus;" + [Environment]::GetEnvironmentVariable("Path", "User"), "User")
```

Open a new terminal so the `Path` change takes effect.

### Option B: build with Go

```sh
go install github.com/joyautomation/nautilus/cmd/naut@latest
```

This puts `naut` in `$(go env GOPATH)/bin` (usually `~/go/bin`), which must be on your `PATH`.

### Check it

```sh
naut version
```

---

## 3. Install VS Code and the nautilus extension

VS Code is the editor for nautilus projects. It isn't required to run `naut`, but the extension gives you syntax highlighting, error checking as you type, live values, and the ladder editor.

### Install VS Code

**macOS** (with [Homebrew](https://brew.sh)):

```sh
brew install --cask visual-studio-code
```

Or download the `.zip` from <https://code.visualstudio.com/download>, unzip it, and drag **Visual Studio Code** into **Applications**.

To get the `code` command in your terminal, open VS Code, press `Cmd+Shift+P`, and run **Shell Command: Install 'code' command in PATH**.

**Windows**: download the **User Installer** from <https://code.visualstudio.com/download> and run it. Leave **Add to PATH** checked so the `code` command works in a new terminal. Or, with winget:

```powershell
winget install -e --id Microsoft.VisualStudioCode
```

**Linux** (Debian/Ubuntu): download the `.deb` from <https://code.visualstudio.com/download>, then:

```sh
sudo apt install ./code_*.deb
```

For Fedora/RHEL use the `.rpm` (`sudo dnf install ./code-*.rpm`). Other distributions: see <https://code.visualstudio.com/docs/setup/linux>.

Check the install:

```sh
code --version
```

### Install the nautilus extension

Install **IEC 61131-3 (nautilus)**:

```sh
code --install-extension joyauto.vscode-iec
```

Or in VS Code, open the Extensions view (`Cmd+Shift+X` on macOS, `Ctrl+Shift+X` on Windows/Linux), search for **vscode-iec**, and click **Install**. It is also on the [VS Code Marketplace](https://marketplace.visualstudio.com/items?itemName=joyauto.vscode-iec) and [Open VSX](https://open-vsx.org/extension/joyauto/vscode-iec).

### Open the project

```sh
code .
```

Run that from this folder, or use **File → Open Folder…** and pick the `Micro820` folder. The extension uses the `naut` command from step 2, so install nautilus first.

---

## 4. Set up the Micro820 (CCW)

In Connected Components Workbench:

1. **Ethernet**: give the controller the static IP **192.168.1.2**, and put your computer on the same subnet (for example 192.168.1.10 / 255.255.255.0).
2. **Modbus TCP server**: enable it under *Controller → Ethernet → Modbus TCP* (port 502).
3. **Modbus Mapping**: create these global variables and map them under *Controller → Modbus Mapping*:

   | CCW variable | Type | Modbus address | nautilus table / address |
   | --- | --- | --- | --- |
   | `ModbusOutputs` | BOOL[0..6] | 00001–00007 | coil 0–6 |
   | `ModbusInputs` | BOOL[0..11] | 10001–10012 | discrete 0–11 |
   | `ModbusReadReg` | WORD[0..3] | 30001–30004 | input 0–3 |
   | `ModbusWriteReg` | WORD | 40001 | holding 0 |

   nautilus addresses are **0-based**: CCW 00001 is coil 0, 40001 is holding 0, and so on.

4. **ProgMapModbus**: a small program that copies the Modbus points to and from the embedded I/O every scan:

   ```
   ModbusInputs[n]  := _IO_EM_DI_nn;      (* n = 0..11 *)
   _IO_EM_DO_nn     := ModbusOutputs[n];  (* n = 0..6  *)
   ModbusReadReg[n] := _IO_EM_AI_nn;      (* n = 0..3  *)
   _IO_EM_AO_00     := ModbusWriteReg;
   ```

5. Download to the controller and put it in **Run** mode.

---

## 5. I/O map

| Tag | Micro820 terminal | Modbus | What it is |
| --- | --- | --- | --- |
| `M820_DI_00_EStop` | I-00 | discrete 0 | E-stop (true = healthy) |
| `M820_DI_01_Stop` | I-01 | discrete 1 | Stop pushbutton (NC, true = not pressed) |
| `M820_DI_02_GreenNO` | I-02 | discrete 2 | Green start pushbutton (NO) |
| `M820_DI_03_WhiteNO` | I-03 | discrete 3 | White pushbutton (NO) |
| `M820_DI_04_BlueNO` | I-04 | discrete 4 | Blue pushbutton, NO contact |
| `M820_DI_05_BlueNC` | I-05 | discrete 5 | Blue pushbutton, NC contact |
| `M820_DI_06` … `M820_DI_11` | I-06 … I-11 | discrete 6–11 | Spare |
| `M820_DO_00_Alarm` | O-00 | coil 0 | Alarm |
| `M820_DO_01_RedPL` | O-01 | coil 1 | Red pilot light (heartbeat) |
| `M820_DO_02_GreenPL` | O-02 | coil 2 | Green pilot light (motor running) |
| `M820_DO_03_WhitePL` | O-03 | coil 3 | White pilot light |
| `M820_DO_04_YellowPL` | O-04 | coil 4 | Yellow pilot light |
| `M820_DO_05_BluePL` | O-05 | coil 5 | Blue pilot light |
| `M820_DO_06` | O-06 | coil 6 | Spare |
| `M820_AI_00` … `M820_AI_03` | AI-00 … AI-03 | input 0–3 | Analog inputs, raw counts (UINT) |
| `M820_AO_00` | AO-00 | holding 0 | Analog output, raw counts (UINT) |
| `M820__Online` | — | (from driver) | True while the Micro820 answers |
| `M820__Outages` | — | (from driver) | Count of times the link has dropped |

`M820__Online` and `M820__Outages` are created by the Modbus driver. When the PLC stops answering, input values hold their last reading, so **every output in the logic is interlocked on `M820__Online`**.

---

## 6. What the logic does

**`main.ld`** (ladder, 50 ms scan):

| Rung | Behavior |
| --- | --- |
| `comms` | `CommsFault` is on whenever the Micro820 is not answering. |
| `blink_off` / `blink_on` | Two TON timers make a 1 s on / 1 s off `Blink` bit. |
| `heartbeat` | Red PL flashes with `Blink`, which proves nautilus is writing to the PLC. |
| `motor` | Green PB starts a `MotorRun` seal-in; Stop or E-stop opening, or losing comms, drops it. Green PL shows `MotorRun`. |
| `white_echo` | White PB lights the White PL. |
| `loop5` | Blue NC contact lights the Yellow PL, so yellow is on until the blue PB is pressed. |
| `loop6` | Blue NO contact lights the Blue PL while the blue PB is pressed. |

**`analog.st`** (Structured Text, 100 ms scan): while online, `M820_AO_00` follows `M820_AI_00` (raw counts). Offline, the last value is held.

---

## 7. Project files

| File | Purpose | Edit it? |
| --- | --- | --- |
| `nautilus.yaml` | Project: tasks, scan times, extra tags, Modbus driver, dashboard address | Yes |
| `devices.yaml` | **Device map.** Micro820 IP address and every Modbus point and tag name | Yes |
| `modbus_manifest.yaml` | Driver bindings, generated from `devices.yaml` | No, regenerate |
| `tags/modbus.yaml` | Tag declarations, generated from `devices.yaml` | No, regenerate |
| `main.ld` | Ladder logic | Yes |
| `analog.st` | Structured Text analog loop | Yes |
| `memory.yaml` | Same project on the in-memory driver (no PLC) | Yes |
| `micro820_test.yaml` | Acceptance tests | Yes |

---

## 8. Commands

Run these from this folder.

```sh
naut check .                       # compile and validate against the real Modbus plan
naut test -m memory.yaml .         # run the acceptance tests offline, no PLC needed
naut run .                         # go live: poll the Micro820 and serve the dashboard
```

While `naut run .` is running, open the dashboard at **<http://127.0.0.1:8080>**. Stop it with `Ctrl+C`.

To check the PLC's Modbus points directly while commissioning:

```sh
naut modbus browse --host 192.168.1.2 --table discrete --count 12
naut modbus browse --host 192.168.1.2 --table coil --count 7
```

---

## 9. Changing the I/O map

Edit **`devices.yaml`**, never the generated files. Then:

```sh
naut modbus import --map devices.yaml   # rewrites modbus_manifest.yaml and tags/modbus.yaml
naut check .
naut test -m memory.yaml .
```

Restart `naut run .` afterwards, because the manifest is read only at startup.

> **If you rename a tag, rename it everywhere.** Tag names in `devices.yaml` become `M820_<tag>` and must match the names used in `main.ld`, `analog.st`, and `micro820_test.yaml`. A program that writes a tag the manifest doesn't know about compiles fine, but that output never reaches the PLC. The test run catches a test that expects a name that no longer exists.

To use a different controller IP, change `host:` under `instances:` in `devices.yaml` and re-run the import.

---

## 10. Troubleshooting

| Symptom | Check |
| --- | --- |
| `CommsFault` stays on / `M820__Online` is false | Ping 192.168.1.2. Is your computer on the same subnet? Is the Modbus TCP server enabled and the controller in Run? |
| Red PL doesn't flash | Comms first (above). Then check that `ProgMapModbus` is running on the Micro820. |
| One lamp never lights | Run `naut modbus browse --host 192.168.1.2 --table coil --count 7` to see whether the coil is set. If it is, look at the output's status LED on the Micro820: LED off means `ProgMapModbus` isn't copying that coil; LED on means wiring or the lamp. If the coil is not set, check that the tag name in `main.ld` matches `modbus_manifest.yaml`. |
| The wrong lamp lights | The lamp colors in `devices.yaml` don't match the panel wiring. Fix the names there, re-import, and update `main.ld`. |
| Motor won't start | E-stop (`DI_00`) and Stop (`DI_01`) must both read **true**. |
