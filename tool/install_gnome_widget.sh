#!/usr/bin/env bash
# Compila los ejecutables de las dos tarjetas e instala la extensión de GNOME para el
# usuario actual, sin privilegios. La clave no se copia: queda un enlace al .env.
# En Wayland, GNOME carga una extensión nueva al volver a iniciar sesión.
set -euo pipefail

readonly UUID="vista-diaria@widget-android-tasks"
readonly REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly DEST="${XDG_DATA_HOME:-$HOME/.local/share}/gnome-shell/extensions/$UUID"
readonly CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/widget-android-tasks"
readonly DCONF_KEY="/org/gnome/shell/enabled-extensions"

mkdir -p "$DEST" "$CONFIG"
cp "$REPO/gnome-extension/$UUID"/{metadata.json,stylesheet.css,*.js} "$DEST/"
(cd "$REPO" && dart compile exe bin/vista_json.dart -o "$DEST/vista-json")
(cd "$REPO" && dart compile exe bin/ahora_json.dart -o "$DEST/ahora-json")

# Un archivo propio no se pisa.
env_link="$CONFIG/task-hub.env"
if [[ -L "$env_link" || ! -e "$env_link" ]]; then
  ln -sfn "$REPO/.env" "$env_link"
fi
[[ -e "$CONFIG/vista.json" ]] || echo "AVISO: falta $CONFIG/vista.json (ver vista.example.json)"

# El interruptor es la lista de dconf que lee GNOME Shell en cada inicio de sesión.
# Se escribe con dconf (la misma base que lee el Shell) y se comprueba al final.
enabled="$(dconf read "$DCONF_KEY")"
if [[ "$enabled" != *"'$UUID'"* ]]; then
  if [[ "$enabled" == *"'"* ]]; then
    updated="${enabled%]}, '$UUID']"
  else
    updated="['$UUID']"
  fi
  dconf write "$DCONF_KEY" "$updated"
fi

# Si la sesión ya conoce la extensión se activa ahora; si es la primera instalación,
# en Wayland se activa al volver a iniciar sesión.
gnome-extensions enable "$UUID" 2>/dev/null || true

if [[ "$(dconf read "$DCONF_KEY")" != *"'$UUID'"* ]]; then
  echo "ERROR: $UUID no quedó en $DCONF_KEY: no arrancará solo." >&2
  exit 1
fi
estado="$(gnome-extensions info "$UUID" 2>/dev/null | awk '/State:/ {print $2}')"

echo "Instalada en $DEST"
echo "Arranca sola en cada inicio de sesión. Estado en esta sesión: ${estado:-desconocido}"
[[ "$estado" == "ACTIVE" ]] || echo "Si no es ACTIVE: cierra sesión y vuelve a entrar."
