#!/usr/bin/env bash
# One-click runner for Linux.
# Run from a terminal:  ./run-linux.sh
# Or mark it executable and double-click it in your file manager
# ("Run in Terminal" / "Execute").

set -euo pipefail
cd "$(dirname "$0")"

echo "============================================"
echo "  Job Application Tracker - Linux launcher"
echo "============================================"
echo

pause_on_exit() {
    local code=$?
    if [ "$code" -ne 0 ]; then
        echo
        echo "[ERROR] The launcher exited with code $code."
        read -n 1 -s -r -p "Press any key to close." || true
        echo
    fi
}
trap pause_on_exit EXIT

# --- Locate a Python 3 interpreter -----------------------------------------
if command -v python3 >/dev/null 2>&1; then
    PY="python3"
else
    echo "[ERROR] Python 3 was not found. Install it with your package manager, e.g.:"
    echo "        Debian/Ubuntu : sudo apt install python3 python3-venv python3-pip"
    echo "        Fedora        : sudo dnf install python3 python3-pip"
    echo "        Arch          : sudo pacman -S python"
    exit 1
fi

# --- Create the virtual environment on first run --------------------------
if [ ! -x ".venv/bin/python" ]; then
    echo "Creating virtual environment in .venv ..."
    if ! "$PY" -m venv .venv 2>/tmp/jat-venv-err; then
        cat /tmp/jat-venv-err
        echo
        echo "[ERROR] Could not create the virtual environment."
        echo "        On Debian/Ubuntu you may need:  sudo apt install python3-venv"
        exit 1
    fi
fi

VENV_PY=".venv/bin/python"

# --- Install / refresh dependencies when requirements.txt changes ---------
if ! cmp -s "requirements.txt" ".venv/requirements.lock"; then
    echo "Installing dependencies ..."
    "$VENV_PY" -m pip install --upgrade pip
    "$VENV_PY" -m pip install -r requirements.txt
    cp "requirements.txt" ".venv/requirements.lock"
fi

# --- Launch --------------------------------------------------------------------
echo
echo "Starting Job Application Tracker ..."
echo "(Close the app window to quit.)"
echo "Note: pywebview needs a system webview. If the window fails to open, install"
echo "      GTK WebKit bindings, e.g. Debian/Ubuntu:"
echo "      sudo apt install gir1.2-webkit2-4.1 python3-gi python3-gi-cairo"
echo
exec "$VENV_PY" app.py
