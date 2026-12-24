# Noctalia OCR

Fast, offline screenshot OCR for [Noctalia](https://github.com/noctalia-dev/noctalia) 5.8+ — English, Arabic (RTL), and numbers via a warm PP-OCRv5 ONNX daemon.

Hooks directly into Noctalia's native freeze-screen region selector (`--pipe-to-command`) and clipboard image preview action. Works on any Wayland compositor running Noctalia (Umbriel, Niri, Hyprland, etc.).

## Requirements

- `noctalia` 5.8+
- `wl-clipboard` (`wl-copy`, `wl-paste`)
- `uv` or Python 3.10+

## Install

```bash
git clone https://github.com/o-qn/Noctalia-OCR.git
cd Noctalia-OCR
./install.sh
```

Installs `noctalia-ocr` and `noctalia-ocr-daemon` to `~/.local/bin/`, creates an isolated virtualenv in `~/.local/share/noctalia-ocr/.venv`, and pre-downloads the PP-OCRv5 ONNX models (~20 MB).

## Setup

### Keybinds & autostart

Autostart `noctalia-ocr-daemon` for instant (~150–250 ms) recognition (it also auto-starts on first use).

**Umbriel** (`~/.config/umbriel/config.toml`):
```toml
[general]
autostart = ["~/.local/bin/noctalia-ocr-daemon"]

[keybinds]
"Ctrl+Alt+O"       = "spawn ~/.local/bin/noctalia-ocr --region"
"Ctrl+Alt+Shift+O" = "spawn ~/.local/bin/noctalia-ocr --clipboard"
```

**Niri** (`~/.config/niri/config.kdl`):
```kdl
binds {
    Ctrl+Alt+O       { spawn-sh "~/.local/bin/noctalia-ocr --region"; }
    Ctrl+Alt+Shift+O { spawn-sh "~/.local/bin/noctalia-ocr --clipboard"; }
}
```

**Hyprland** (`hyprland.conf`):
```ini
exec-once = ~/.local/bin/noctalia-ocr-daemon
bind = CTRL ALT, O, exec, ~/.local/bin/noctalia-ocr --region
bind = CTRL ALT SHIFT, O, exec, ~/.local/bin/noctalia-ocr --clipboard
```

### Noctalia clipboard preview button

Add to `~/.config/noctalia/config.toml` to get a one-click OCR button on image previews in Noctalia's clipboard panel:

```toml
[shell]
clipboard_image_action_command = "/home/<user>/.local/bin/noctalia-ocr"
```

## Usage

```bash
noctalia-ocr --region            # freeze-screen confirm-region -> Enter to OCR (Ctrl+C/S copies/saves image)
noctalia-ocr --region --instant  # OCR immediately on mouse release
noctalia-ocr --clipboard         # OCR image currently in Wayland clipboard
noctalia-ocr image.png --stdout  # print extracted text to stdout
```

## NixOS

Works out of the box with `./install.sh` — `noctalia-ocr-daemon` automatically resolves `libstdc++.so.6`, `libgcc_s.so.1`, and `libz.so.1` from `NIX_LD_LIBRARY_PATH` / `/run/current-system/sw/share/nix-ld/lib` (or `/nix/store`) for Nix-packaged Python before importing `numpy`/`onnxruntime`/`opencv`.

You can also point `NOCTALIA_OCR_PYTHON` at a custom Nix Python environment containing `rapidocr`, `python-bidi`, `onnxruntime`, `opencv4`, and `pillow`.
