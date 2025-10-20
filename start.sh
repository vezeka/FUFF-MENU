#!/bin/bash

# Quick start script for FUFF-MENU
# Runs setup check and launches the menu

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if setup has been run
if [[ ! -f "$SCRIPT_DIR/fuff-menu.sh" ]]; then
    echo "Error: fuff-menu.sh not found"
    exit 1
fi

# Quick dependency check
if ! command -v ffuf &> /dev/null; then
    echo "ffuf is not installed. Running setup..."
    "$SCRIPT_DIR/setup.sh"
    exit $?
fi

# Check if wordlist path is configured
if grep -q 'WORDLIST_BASE="/usr/share/wordlists/seclists"' "$SCRIPT_DIR/fuff-menu.sh"; then
    # Default path, might need configuration
    if [[ ! -d "/usr/share/wordlists/seclists" ]]; then
        echo "SecLists not found in default location. Running setup..."
        "$SCRIPT_DIR/setup.sh"
        exit $?
    fi
fi

# Launch menu
exec "$SCRIPT_DIR/fuff-menu.sh"
