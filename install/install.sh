#!/usr/bin/env bash
# Green Profiler Installer for macOS and Linux
# Usage: curl -fsSL https://greenprofiler.github.io/install/install.sh | bash

set -e

echo "=========================================================="
echo "   Installing Green Profiler CLI v1.9.2 (Rust Engine)     "
echo "=========================================================="

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Linux*)
    ASSET_NAME="GreenProfiler-v1.9.2-linux-x64.zip"
    ;;
  Darwin*)
    if [ "$ARCH" = "arm64" ]; then
      ASSET_NAME="GreenProfiler-v1.9.2-darwin-arm64.zip"
    else
      ASSET_NAME="GreenProfiler-v1.9.2-darwin-x64.zip"
    fi
    ;;
  *)
    echo "[ERROR] Unsupported operating system: $OS"
    exit 1
    ;;
esac

INSTALL_DIR="${HOME}/.greenprofiler/bin"
mkdir -p "$INSTALL_DIR"

URL="https://github.com/greenprofiler/greenprofiler/releases/latest/download/${ASSET_NAME}"
TEMP_ZIP="/tmp/greenprofiler.zip"
TEMP_DIR="/tmp/greenprofiler_extract"

echo "-> Downloading ${ASSET_NAME}..."
curl -fsSL "$URL" -o "$TEMP_ZIP"

echo "-> Extracting to ${INSTALL_DIR}..."
rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"
unzip -q -o "$TEMP_ZIP" -d "$TEMP_DIR"

BIN_PATH=$(find "$TEMP_DIR" -type f -name "greenprofiler" | head -n 1)
if [ -z "$BIN_PATH" ]; then
  BIN_PATH=$(find "$TEMP_DIR" -type f -name "greenprofiler.exe" | head -n 1)
fi

if [ -n "$BIN_PATH" ]; then
  cp "$BIN_PATH" "${INSTALL_DIR}/greenprofiler"
  ln -sf "${INSTALL_DIR}/greenprofiler" "${INSTALL_DIR}/gp" 2>/dev/null || cp "$BIN_PATH" "${INSTALL_DIR}/gp"
  chmod +x "${INSTALL_DIR}/greenprofiler" "${INSTALL_DIR}/gp"
else
  echo "[ERROR] Executable binary not found in downloaded archive."
  exit 1
fi

rm -f "$TEMP_ZIP"
rm -rf "$TEMP_DIR"

# Configure shell profile: PATH + alias gp=greenprofiler
SHELL_NAME=$(basename "${SHELL:-bash}")

# Collect candidate profiles (in priority order)
PROFILES=""
if [ "$SHELL_NAME" = "zsh" ]; then
  PROFILES="$HOME/.zshrc"
elif [ "$SHELL_NAME" = "fish" ]; then
  FISH_CONF_DIR="${HOME}/.config/fish/conf.d"
  mkdir -p "$FISH_CONF_DIR"
  FISH_CONF="${FISH_CONF_DIR}/greenprofiler.fish"
  if ! grep -q "greenprofiler" "$FISH_CONF" 2>/dev/null; then
    printf 'set -x PATH "%s" $PATH\nalias gp greenprofiler\n' "$INSTALL_DIR" > "$FISH_CONF"
    echo "-> Configured fish shell: $FISH_CONF"
  fi
  PROFILES=""
else
  # bash / sh / unknown — try both
  PROFILES="$HOME/.bashrc $HOME/.bash_profile"
fi

ALIAS_LINE='alias gp="greenprofiler"'
PATH_LINE="export PATH=\"\$HOME/.greenprofiler/bin:\$PATH\""

for PROFILE_FILE in $PROFILES; do
  if [ -f "$PROFILE_FILE" ] || [ "$PROFILE_FILE" = "$HOME/.bashrc" ]; then
    touch "$PROFILE_FILE"
    # Add PATH if missing
    if ! grep -q ".greenprofiler/bin" "$PROFILE_FILE" 2>/dev/null; then
      echo "" >> "$PROFILE_FILE"
      echo "# Green Profiler CLI" >> "$PROFILE_FILE"
      echo "$PATH_LINE" >> "$PROFILE_FILE"
      echo "-> Added PATH to ${PROFILE_FILE}."
    fi
    # Add alias gp if missing
    if ! grep -q "alias gp" "$PROFILE_FILE" 2>/dev/null; then
      echo "$ALIAS_LINE" >> "$PROFILE_FILE"
      echo "-> Added alias gp to ${PROFILE_FILE}."
    fi
    break  # only update first matching profile
  fi
done

echo ""
echo "Green Profiler v1.9.2 successfully installed to ${INSTALL_DIR}!"
echo "Run: source ~/.bashrc (or ~/.zshrc) OR open a new terminal, then:"
echo "  greenprofiler version"
echo "  gp version"
echo ""
echo "Website: https://greenprofiler.github.io"
