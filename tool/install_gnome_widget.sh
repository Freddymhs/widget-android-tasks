#!/usr/bin/env bash
# Compila el ejecutable de la vista e instala la extensión de GNOME para el
# usuario actual, sin privilegios. La clave no se copia: queda un enlace al .env.
# En Wayland, GNOME carga una extensión nueva al volver a iniciar sesión.
set -euo pipefail

readonly UUID="vista-diaria@widget-android-tasks"
readonly REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly DEST="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions/$UUID"
readonly CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/widget-android-tasks"
readonly SCHEMA="org.gnome.shell"
readonly KEY="enabled-extensions"

mkdir -p "$DEST" "$CONFIG"
cp "$REPO/gnome-extension/$UUID"/{metadata.json,extension.js,model.js,render.js,stylesheet.css} "$DEST/"
(cd "$REPO" && dart compile exe bin/vista_json.dart -o "$DEST/vista-json")

# Un archivo propio no se pisa.
env_link="$CONFIG/task-hub.env"
if [[ -L "$env_link" || ! -e "$env_link" ]]; then
  ln -sfn "$REPO/.env" "$env_link"
fi
[[ -e "$CONFIG/vista.json" ]] || echo "AVISO: falta $CONFIG/vista.json (ver vista.example.json)"

enabled="$(gsettings get "$SCHEMA" "$KEY")"
if [[ "$enabled" != *"'$UUID'"* ]]; then
  if [[ "$enabled" == *"'"* ]]; then
    updated="${enabled%]}, '$UUID']"
  else
    updated="['$UUID']"
  fi
  gsettings set "$SCHEMA" "$KEY" "$updated"
fi

echo "Instalada en $DEST"
echo "Para verla: cierra sesión y vuelve a entrar."
