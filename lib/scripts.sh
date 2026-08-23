#!/usr/bin/env bash
# ==============================================================================
#  LIB/SCRIPTS.SH - Creación de Scripts de Utilidad en ~/.local/bin/
# ==============================================================================

setup_custom_scripts() {
    log_info "6. Creando scripts de utilidad y applets Rofi en $BIN_DIR..."

    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] Crear scripts de utilidad y applets Rofi en $BIN_DIR${CLR_RESET}"
        return 0
    fi

    run_as_user mkdir -p "$BIN_DIR"

    # 1. Script: launch_polybar (Detecta monitores y lanza el estilo activo del Rice)
    cat << 'EOF' > "$BIN_DIR/launch_polybar"
#!/usr/bin/env bash
killall -q polybar
while pgrep -u $UID -x polybar >/dev/null; do sleep 0.1; done

CURRENT_THEME="$HOME/.config/polybar/config.ini"

if [ -f "$HOME/.config/bspwm/current_rice" ]; then
    RICE="$(cat "$HOME/.config/bspwm/current_rice")"
    if [ -f "$HOME/.config/bspwm/rices/$RICE/polybar.ini" ]; then
        CURRENT_THEME="$HOME/.config/bspwm/rices/$RICE/polybar.ini"
    fi
fi

BARS=$(grep -Po '^\[bar/\K[^\]]+' "$CURRENT_THEME" 2>/dev/null)
[ -z "$BARS" ] && BARS="main"

if type "xrandr" > /dev/null 2>&1; then
    for m in $(xrandr --query | grep " connected" | cut -d" " -f1); do
        for b in $BARS; do
            MONITOR=$m polybar --reload "$b" -c "$CURRENT_THEME" &
        done
    done
else
    for b in $BARS; do
        polybar --reload "$b" -c "$CURRENT_THEME" &
    done
fi
EOF

    # 2. Script: rice_gtk_sync (Sincroniza GTK3/4, Iconos y Cursor según el Rice)
    cat << 'EOF' > "$BIN_DIR/rice_gtk_sync"
#!/usr/bin/env bash
RICE="${1:-$(cat ~/.config/bspwm/current_rice 2>/dev/null)}"
ENV_FILE="$HOME/.config/bspwm/rices/$RICE/theme.env"

if [ -f "$ENV_FILE" ]; then
    source "$ENV_FILE"
    [ -n "$GTK_THEME" ] && gsettings set org.gnome.desktop.interface gtk-theme "$GTK_THEME" 2>/dev/null
    [ -n "$ICON_THEME" ] && gsettings set org.gnome.desktop.interface icon-theme "$ICON_THEME" 2>/dev/null
    [ -n "$CURSOR_THEME" ] && gsettings set org.gnome.desktop.interface cursor-theme "$CURSOR_THEME" 2>/dev/null
    notify-send -u low "Rice & GTK Sync" "Rice: $RICE | Tema GTK: $GTK_THEME"
fi
EOF

    # 3. Script: rice_swapper (Cambiador de Rice Global)
    cat << 'EOF' > "$BIN_DIR/rice_swapper"
#!/usr/bin/env bash
TARGET_RICE="$1"
RICES_DIR="$HOME/.config/bspwm/rices"
ENV_FILE="$RICES_DIR/$TARGET_RICE/theme.env"

if [ -f "$ENV_FILE" ]; then
    echo "$TARGET_RICE" > "$HOME/.config/bspwm/current_rice"
    source "$ENV_FILE"

    bspc config normal_border_color   "$BORDER_NORMAL"
    bspc config active_border_color   "$BORDER_ACTIVE"
    bspc config focused_border_color  "$BORDER_FOCUSED"
    bspc config presel_feedback_color "$BORDER_PRESEL"

    "$HOME/.local/bin/launch_polybar" &
    "$HOME/.local/bin/rice_gtk_sync" "$TARGET_RICE" &

    notify-send -u normal "Multi-Rice Swapped" "Estilo activo: $RICE_NAME\n$RICE_DESC"
fi
EOF

    # 4. Script: rofi_wallpaper_picker (Selector de Wallpapers con Miniaturas en Rofi)
    cat << 'EOF' > "$BIN_DIR/rofi_wallpaper_picker"
#!/usr/bin/env bash
WALL_DIR="$HOME/Pictures/wallpapers"
if [ ! -d "$WALL_DIR" ]; then
    notify-send -u critical "Wallpaper Picker" "Directorio $WALL_DIR no existe."
    exit 1
fi

SELECTED=$(find "$WALL_DIR" -type f \( -iname "*.jpg" -o -iname "*.png" -o -iname "*.webp" \) | rofi -dmenu -i -p "Seleccionar Wallpaper:" -theme-str 'listview { columns: 2; lines: 5; }')

if [ -n "$SELECTED" ]; then
    feh --bg-fill "$SELECTED"
    notify-send -u low "Wallpaper Aplicado" "$(basename "$SELECTED")"
fi
EOF

    # 5. Script: rofi_display_layout (Gestor Multimonitor con xrandr)
    cat << 'EOF' > "$BIN_DIR/rofi_display_layout"
#!/usr/bin/env bash
OPTIONS="1. 🖥️ Monitores Duplicados\n2. ➡️ Extender a la Derecha\n3. ⬅️ Extender a la Izquierda\n4. 💻 Solo Laptop\n5. 📺 Solo Monitor Externo"
CHOSEN=$(echo -e "$OPTIONS" | rofi -dmenu -i -p "Configuración de Pantalla:")

INTERNAL=$(xrandr | grep "connected" | grep -v "disconnected" | grep -E "eDP|LVDS" | cut -d" " -f1 | head -n1)
EXTERNAL=$(xrandr | grep "connected" | grep -v "disconnected" | grep -vE "eDP|LVDS" | cut -d" " -f1 | head -n1)

case "$CHOSEN" in
    "1."*) xrandr --output "$INTERNAL" --auto --output "$EXTERNAL" --auto --same-as "$INTERNAL" ;;
    "2."*) xrandr --output "$INTERNAL" --auto --output "$EXTERNAL" --auto --right-of "$INTERNAL" ;;
    "3."*) xrandr --output "$INTERNAL" --auto --output "$EXTERNAL" --auto --left-of "$INTERNAL" ;;
    "4."*) xrandr --output "$INTERNAL" --auto --output "$EXTERNAL" --off ;;
    "5."*) xrandr --output "$INTERNAL" --off --output "$EXTERNAL" --auto ;;
esac

"$HOME/.local/bin/launch_polybar" &
EOF

    # 6. Script: rofi_audio_switcher (Selector de Salida de Audio Pipewire)
    cat << 'EOF' > "$BIN_DIR/rofi_audio_switcher"
#!/usr/bin/env bash
SINKS=$(pactl list short sinks | awk '{print $1 " - " $2}')
CHOSEN=$(echo "$SINKS" | rofi -dmenu -i -p "Seleccionar Salida de Audio:")

if [ -n "$CHOSEN" ]; then
    SINK_ID=$(echo "$CHOSEN" | awk '{print $1}')
    pactl set-defaultsink "$SINK_ID"
    notify-send -u low "Audio Switcher" "Salida predeterminada cambiada a ID: $SINK_ID"
fi
EOF

    # 7. Script: bspwm_scratchpad (Gestor de Scratchpads Flotantes con tdrop / bspc)
    cat << 'EOF' > "$BIN_DIR/bspwm_scratchpad"
#!/usr/bin/env bash
TYPE="${1:-terminal}"
case "$TYPE" in
    "terminal")
        tdrop -am -w 80% -h 70% -x 10% -y 15% kitty --name scratchpad_term
        ;;
    "calc")
        tdrop -am -w 40% -h 50% -x 30% -y 25% kitty --name scratchpad_calc -e python3
        ;;
    "music")
        tdrop -am -w 85% -h 75% -x 7.5% -y 12.5% kitty --name scratchpad_music -e htop
        ;;
esac
EOF

    # 8. Script: bspwm-healthcheck (Diagnóstico del Estado del Sistema y Optimizaciones)
    cat << 'EOF' > "$BIN_DIR/bspwm-healthcheck"
#!/usr/bin/env bash
echo "=== BSPWM ARCH HEALTHCHECK & DIAGNOSTIC ==="
echo "Usuario actual: $(whoami)"
echo "Kernel: $(uname -r)"
echo ""
echo "--- Procesos de Fondo ---"
for proc in bspwm sxhkd polybar picom dunst; do
    if pgrep -x "$proc" >/dev/null; then
        echo "  [OK] $proc está en ejecución."
    else
        echo "  [ALERTA] $proc NO está corriendo."
    fi
done

echo ""
echo "--- Diagnóstico de Memoria ---"
free -h

echo ""
echo "--- Archivos de Configuración ---"
[ -f "$HOME/.config/bspwm/bspwmrc" ] && echo "  [OK] bspwmrc presente" || echo "  [ERROR] bspwmrc ausente"
[ -f "$HOME/.config/sxhkd/sxhkdrc" ] && echo "  [OK] sxhkdrc presente" || echo "  [ERROR] sxhkdrc ausente"

echo ""
echo "Salud del sistema evaluada correctamente."
EOF

    # Otorgar permisos de ejecución a todos los scripts
    chmod +x "$BIN_DIR"/*
    fix_permissions "$BIN_DIR"
    log_success "Scripts de utilidad y applets de Rofi creados en $BIN_DIR."
}
