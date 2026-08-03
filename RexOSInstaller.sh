#!/bin/bash

clear

echo "================================"
echo "    RexSmartOS Installer v0.1"
echo "================================"
echo ""

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "[1/3] Checking files..."

if [ ! -f "$SCRIPT_DIR/.bashrc" ] || [ ! -f "$SCRIPT_DIR/.rexrc" ]; then
    echo "Error: File RexSmartOS tidak lengkap!"
    exit 1
fi

echo "OK"
echo ""

echo "[2/3] Backup old .bashrc..."

if [ -f "$HOME/.bashrc" ]; then
    cp "$HOME/.bashrc" "$HOME/.bashrc.backup"
    echo "Backup saved: ~/.bashrc.backup"
fi

echo ""

echo "[3/3] Installing RexSmartOS..."

cp "$SCRIPT_DIR/.bashrc" "$HOME/.bashrc"
cp "$SCRIPT_DIR/.rexrc" "$HOME/.rexrc"

echo ""
echo "================================"
echo " RexSmartOS Installed!"
echo "================================"
echo ""
echo "Restart Termux or run:"
echo ""
echo "source ~/.bashrc"
echo ""
