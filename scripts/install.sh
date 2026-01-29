#!/bin/bash
set -e

APP_NAME="SoundTray"
APP_BUNDLE=".build/release/$APP_NAME.app"
INSTALL_DIR="/Applications"

# Always rebuild
./scripts/build-app.sh

# Quit the app if running
if pgrep -x "$APP_NAME" > /dev/null; then
    echo "Quitting running instance..."
    pkill -x "$APP_NAME" || true
    sleep 1
fi

# Remove old version
if [ -d "$INSTALL_DIR/$APP_NAME.app" ]; then
    echo "Removing old version..."
    rm -rf "$INSTALL_DIR/$APP_NAME.app"
fi

# Install
echo "Installing to $INSTALL_DIR..."
cp -r "$APP_BUNDLE" "$INSTALL_DIR/"

echo "Done! Opening $APP_NAME..."
open "$INSTALL_DIR/$APP_NAME.app"
