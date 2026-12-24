#!/usr/bin/env bash
set -euo pipefail

# Install noctalia-ocr & noctalia-ocr-daemon into ~/.local/bin and provision
# the isolated PP-OCRv5 (EN + AR + Numbers) environment under ~/.local/share/noctalia-ocr.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${HOME}/.local/bin"
OCR_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/noctalia-ocr"
VENV_DIR="$OCR_HOME/.venv"

mkdir -p "$BIN_DIR" "$OCR_HOME"
install -m755 "$SCRIPT_DIR/bin/noctalia-ocr" "$BIN_DIR/noctalia-ocr"
install -m755 "$SCRIPT_DIR/bin/noctalia-ocr-daemon" "$BIN_DIR/noctalia-ocr-daemon"

if [[ -n "${NOCTALIA_OCR_PYTHON:-}" && -x "$NOCTALIA_OCR_PYTHON" ]]; then
    PY="$NOCTALIA_OCR_PYTHON"
    printf '==> Using NOCTALIA_OCR_PYTHON=%s\n' "$PY"
elif command -v uv >/dev/null 2>&1; then
    if [[ ! -x "$VENV_DIR/bin/python" ]]; then
        printf '==> Creating virtualenv in %s\n' "$VENV_DIR"
        if [[ -e /etc/NIXOS ]]; then
            uv venv "$VENV_DIR" --python-preference only-system || python3 -m venv "$VENV_DIR"
        else
            uv venv "$VENV_DIR" --python 3.12 || uv venv "$VENV_DIR"
        fi
    fi
    printf '==> Installing RapidOCR (PP-OCRv5 + RTL) and ONNX Runtime\n'
    uv pip install --python "$VENV_DIR/bin/python" \
        rapidocr python-bidi onnxruntime opencv-python-headless pillow
    PY="$VENV_DIR/bin/python"
else
    if [[ ! -x "$VENV_DIR/bin/python" ]]; then
        printf '==> Creating virtualenv in %s\n' "$VENV_DIR"
        python3 -m venv "$VENV_DIR"
    fi
    printf '==> Installing RapidOCR (PP-OCRv5 + RTL) and ONNX Runtime\n'
    "$VENV_DIR/bin/pip" install --upgrade \
        rapidocr python-bidi onnxruntime opencv-python-headless pillow
    PY="$VENV_DIR/bin/python"
fi

printf '==> Pre-downloading PP-OCRv5 ONNX models (det + Arabic + English)\n'
"$PY" "$BIN_DIR/noctalia-ocr-daemon" --warmup

LOCK_FILE="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/noctalia-ocr.lock"
if [[ -f "$LOCK_FILE" ]]; then
    OLD_PID="$(tr -cd '0-9' < "$LOCK_FILE" || true)"
    if [[ -n "$OLD_PID" ]] && kill -0 "$OLD_PID" 2>/dev/null; then
        kill "$OLD_PID" 2>/dev/null || true
    fi
fi

printf 'Installed noctalia-ocr to %s\n' "$BIN_DIR"
