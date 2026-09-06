#!/bin/bash
# One-click runner for macOS.
# Double-click this file in Finder to install dependencies and launch the
# Job Application Tracker. (If macOS blocks it: right-click > Open the first time,
# or run `xattr -d com.apple.quarantine run-macos.command` in Terminal.)

set -euo pipefail
cd "$(dirname "$0")"

echo "============================================"
echo "  Job Application Tracker - macOS launcher"
echo "============================================"
echo

pause_on_exit() {
    local code=$?
    if [ "$code" -ne 0 ]; then
        echo
        echo "[ERROR] The launcher exited with code $code."
        read -n 1 -s -r -p "Press any key to close this window."
        echo
    fi
}
trap pause_on_exit EXIT

# --- Locate a Python 3 interpreter -----------------------------------------
if command -v python3 >/dev/null 2>&1; then
    PY="python3"
else
    echo "[ERROR] Python 3 was not found."
    echo "        Install it from https://www.python.org/downloads/"
    echo "        or with Homebrew: brew install python"
    exit 1
fi

# --- Create the virtual environment on first run --------------------------
if [ ! -x ".venv/bin/python" ]; then
    echo "Creating virtual environment in .venv ..."
    "$PY" -m venv .venv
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
echo
exec "$VENV_PY" app.py
