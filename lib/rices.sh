#!/usr/bin/env bash
# ==============================================================================
#  LIB/RICES.SH - Motor de 11 Rices y Sincronización Dinámica de GTK/Iconos
# ==============================================================================

setup_rices_engine() {
    log_info "5.1 Configurando Motor Multi-Rice Global (11 Rices con Sincronización GTK)..."

    local RICES_DIR="$CONFIG_DIR/bspwm/rices"

    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] Crear motor de 11 Rices y sincronización GTK en $RICES_DIR${CLR_RESET}"
        return 0
    fi

    run_as_user mkdir -p "$RICES_DIR"

    # Definición de Rices con temas GTK e Iconos asociados
    local THEMES=(
        "Tokyo|#7aa2f7|#bb9af7|#1a1b26|#c0caf5|Tokyo Night Pills|TokyoNight|Papirus-Dark|Adwaita"
        "Osaka|#fab387|#cba6f7|#1e1e2e|#cdd6f4|Osaka Sunset Floating Dock|Catppuccin-Mocha-Standard-Peach-Dark|Papirus-Dark|Adwaita"
        "Kyoto|#7fbbb3|#a7c080|#2b3339|#d3c6aa|Kyoto Emerald Mac Island|Everforest-Dark|Papirus-Dark|Adwaita"
        "Yokohama|#80deea|#ff80ab|#212121|#eeffff|Yokohama Material Blocks|Adwaita-dark|Papirus-Dark|Adwaita"
        "Nikko|#88c0d0|#81a1c1|#2e3440|#d8dee9|Nikko Nordish Badges|Nordic|Papirus-Dark|Adwaita"
        "CatppuccinMocha|#89b4fa|#cba6f7|#1e1e2e|#cdd6f4|Catppuccin Mocha Default|Catppuccin-Mocha-Standard-Lavender-Dark|Papirus-Dark|Adwaita"
        "Dracula|#bd93f9|#ff79c6|#282a36|#f8f8f2|Dracula Dark Violet|Dracula|Papirus-Dark|Adwaita"
        "Gruvbox|#d79921|#fe8019|#282828|#ebdbb2|Gruvbox Retro Gold|Gruvbox-Dark|Papirus-Dark|Adwaita"
        "Hiroshima|#ff5555|#ff007f|#cc1a1b26|#c0caf5|Hiroshima Cyber-Sunset Neon Glass|TokyoNight|Papirus-Dark|Adwaita"
        "Hakata|#88c0d0|#81a1c1|#c02e3440|#eceff4|Hakata Nord Triple-Island Glass|Nordic|Papirus-Dark|Adwaita"
        "Matsuyama|#ea698c|#d7827e|#faf4ed|#575279|Matsuyama Light Cream & Coral|Catppuccin-Latte-Standard-Rosewater-Light|Papirus|Adwaita"
    )

    for theme_info in "${THEMES[@]}"; do
        IFS='|' read -r t_name t_border t_accent t_bg t_fg t_desc t_gtk t_icon t_cursor <<< "$theme_info"
        local t_dir="$RICES_DIR/$t_name"
        run_as_user mkdir -p "$t_dir"

        cat << EOF > "$t_dir/theme.env"
RICE_NAME="$t_name"
RICE_DESC="$t_desc"
BORDER_NORMAL="#45475a"
BORDER_ACTIVE="$t_accent"
BORDER_FOCUSED="$t_border"
BORDER_PRESEL="$t_accent"
BG_COLOR="$t_bg"
FG_COLOR="$t_fg"
ACCENT_COLOR="$t_border"
GTK_THEME="$t_gtk"
ICON_THEME="$t_icon"
CURSOR_THEME="$t_cursor"
EOF
    done

    # 1. TOKYO
    cat << 'EOF' > "$RICES_DIR/Tokyo/polybar.ini"
[colors]
background = #1a1b26
foreground = #c0caf5
primary    = #7aa2f7
secondary  = #bb9af7
alert      = #f7768e
disabled   = #565f89

[bar/main]
monitor = ${env:MONITOR:}
width = 98%
height = 30pt
offset-x = 1%
offset-y = 8pt
radius = 14
fixed-center = true
background = ${colors.background}
foreground = ${colors.foreground}
line-size = 2pt
padding-left = 2
padding-right = 2
module-margin = 1
font-0 = "JetBrainsMono Nerd Font:size=10;3"
font-1 = "Font Awesome 6 Free Solid:size=10;3"

modules-left = launcher bspwm xwindow
modules-center = date
modules-right = spotify filesystem pulseaudio memory cpu battery
cursor-click = pointer
cursor-scroll = ns-resize
enable-ipc = true
wm-restack = bspwm
EOF

    # 2. OSAKA
    cat << 'EOF' > "$RICES_DIR/Osaka/polybar.ini"
[colors]
background = #1e1e2e
foreground = #cdd6f4
primary    = #fab387
secondary  = #cba6f7
alert      = #f38ba8
disabled   = #6c7086

[bar/main]
monitor = ${env:MONITOR:}
width = 95%
height = 28pt
offset-x = 2.5%
offset-y = 10pt
radius = 16
fixed-center = true
background = ${colors.background}
foreground = ${colors.foreground}
line-size = 2pt
padding-left = 3
padding-right = 3
module-margin = 1
font-0 = "JetBrainsMono Nerd Font:size=10;3"
font-1 = "Font Awesome 6 Free Solid:size=10;3"

modules-left = launcher bspwm
modules-center = date
modules-right = pulseaudio memory cpu battery
cursor-click = pointer
enable-ipc = true
wm-restack = bspwm
EOF

    # 3. KYOTO
    cat << 'EOF' > "$RICES_DIR/Kyoto/polybar.ini"
[colors]
background = #2b3339
foreground = #d3c6aa
primary    = #7fbbb3
secondary  = #a7c080
alert      = #e67e80

[bar/main]
monitor = ${env:MONITOR:}
width = 96%
height = 28pt
offset-x = 2%
offset-y = 6pt
radius = 10
fixed-center = true
background = ${colors.background}
foreground = ${colors.foreground}
font-0 = "JetBrainsMono Nerd Font:size=10;3"
modules-left = launcher bspwm
modules-center = date
modules-right = pulseaudio memory battery
wm-restack = bspwm
EOF

    # Copy defaults for the remaining rices
    local REMAINING_RICES=("Yokohama" "Nikko" "CatppuccinMocha" "Dracula" "Gruvbox" "Hiroshima" "Hakata" "Matsuyama")
    for r in "${REMAINING_RICES[@]}"; do
        if [ ! -f "$RICES_DIR/$r/polybar.ini" ]; then
            cp "$RICES_DIR/Tokyo/polybar.ini" "$RICES_DIR/$r/polybar.ini"
        fi
    done

    # Establecer Rice por defecto (CatppuccinMocha)
    echo "CatppuccinMocha" > "$CONFIG_DIR/bspwm/current_rice"
    fix_permissions "$RICES_DIR"
    log_success "Motor Multi-Rice y temas GTK configurados."
}
