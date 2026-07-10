#!/usr/bin/env bash
# Timelapse — installer for CachyOS / Arch-based Linux.
# Installs the app to ~/.local/share/timelapse, a launcher to ~/.local/bin,
# and a desktop entry so it shows up in your app launcher (wofi/rofi/etc).
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$DATA_DIR/timelapse"
BIN_DIR="$HOME/.local/bin"
DESKTOP_DIR="$DATA_DIR/applications"
PORT=8737

mkdir -p "$APP_DIR" "$BIN_DIR" "$DESKTOP_DIR"
install -m 644 "$SRC_DIR/index.html" "$APP_DIR/index.html"

# ── Launcher ────────────────────────────────────────────────────────────
cat > "$BIN_DIR/timelapse" <<LAUNCHER
#!/usr/bin/env bash
# Serves the app on localhost (camera access requires a secure context)
# and opens it in a chromeless app window.
APP_DIR="$APP_DIR"
PORT=$PORT
URL="http://127.0.0.1:\$PORT"

# Start the tiny static server if it isn't already running.
if ! (exec 3<>"/dev/tcp/127.0.0.1/\$PORT") 2>/dev/null; then
    python3 -m http.server "\$PORT" --bind 127.0.0.1 --directory "\$APP_DIR" >/dev/null 2>&1 &
    disown
    for _ in \$(seq 1 20); do
        (exec 3<>"/dev/tcp/127.0.0.1/\$PORT") 2>/dev/null && break
        sleep 0.1
    done
fi

# Prefer a Chromium-family browser: --app gives a clean, native-feeling window.
for browser in chromium brave google-chrome-stable thorium vivaldi microsoft-edge-stable; do
    if command -v "\$browser" >/dev/null 2>&1; then
        exec "\$browser" --app="\$URL"
    fi
done

if command -v firefox >/dev/null 2>&1; then
    exec firefox --new-window "\$URL"
fi

exec xdg-open "\$URL"
LAUNCHER
chmod +x "$BIN_DIR/timelapse"

# ── Desktop entry ───────────────────────────────────────────────────────
cat > "$DESKTOP_DIR/timelapse.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=Timelapse
Comment=Webcam timelapse recorder
Exec=$BIN_DIR/timelapse
Icon=camera-video
Terminal=false
Categories=AudioVideo;Video;Recorder;
Keywords=webcam;timelapse;camera;video;
DESKTOP

command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DESKTOP_DIR" || true

echo "Installed."
echo "  App:      $APP_DIR/index.html"
echo "  Launcher: $BIN_DIR/timelapse"
echo "  Desktop:  $DESKTOP_DIR/timelapse.desktop"
echo
echo "Run 'timelapse' or find Timelapse in your app launcher."
case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) echo "Note: $BIN_DIR is not on your PATH — add it or launch via the desktop entry." ;;
esac
