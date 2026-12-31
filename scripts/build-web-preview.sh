#!/usr/bin/env bash
set -euo pipefail
mkdir -p /tmp/godot-bin "$HOME/.local/share/godot/export_templates/4.6.stable" web-game/fonts
curl -L --fail --retry 3 -o web-game/fonts/NotoSansSinhala-Regular.ttf https://raw.githubusercontent.com/notofonts/noto-fonts/main/hinted/ttf/NotoSansSinhala/NotoSansSinhala-Regular.ttf
curl -L --fail --retry 3 -o /tmp/godot.zip https://github.com/godotengine/godot/releases/download/4.6-stable/Godot_v4.6-stable_linux.x86_64.zip
unzip -oq /tmp/godot.zip -d /tmp/godot-bin
chmod +x /tmp/godot-bin/Godot_v4.6-stable_linux.x86_64
curl -L --fail --retry 3 -o /tmp/templates.tpz https://github.com/godotengine/godot/releases/download/4.6-stable/Godot_v4.6-stable_export_templates.tpz
unzip -oq /tmp/templates.tpz -d /tmp/godot-templates
cp -a /tmp/godot-templates/templates/. "$HOME/.local/share/godot/export_templates/4.6.stable/"
/tmp/godot-bin/Godot_v4.6-stable_linux.x86_64 --headless --editor --path web-game --import
mkdir -p web-game/build
/tmp/godot-bin/Godot_v4.6-stable_linux.x86_64 --headless --path web-game --export-release "Web"
