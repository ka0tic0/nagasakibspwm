#!/usr/bin/env bash
# ==============================================================================
#  LIB/PACKAGES.SH - Optimización de Pacman e Instalación de Paquetes (Pacman/AUR)
# ==============================================================================

optimize_pacman_conf() {
    log_info "Optimizando /etc/pacman.conf (ParallelDownloads e ILoveCandy)..."
    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] Optimizar pacman.conf${CLR_RESET}"
        return 0
    fi

    # Habilitar ParallelDownloads
    if grep -q "^#ParallelDownloads" /etc/pacman.conf; then
        run_as_root sed -i 's/^#ParallelDownloads = 5/ParallelDownloads = 5/' /etc/pacman.conf
    elif ! grep -q "^ParallelDownloads" /etc/pacman.conf; then
        run_as_root sed -i '/\[options\]/a ParallelDownloads = 5' /etc/pacman.conf
    fi

    # Habilitar ILoveCandy
    if ! grep -q "ILoveCandy" /etc/pacman.conf; then
        run_as_root sed -i '/ParallelDownloads/a ILoveCandy' /etc/pacman.conf
    fi

    # Habilitar Color en la salida
    if grep -q "^#Color" /etc/pacman.conf; then
        run_as_root sed -i 's/^#Color/Color/' /etc/pacman.conf
    fi

    log_success "Pacman optimizado con descargas paralelas."
}

install_official_packages() {
    log_section "2. INSTALACIÓN DE PAQUETES OFICIALES (PACMAN)"
    optimize_pacman_conf

    local PACMAN_PKGS=(
        # Servidor X & utilidades de display
        xorg-server xorg-xinit xorg-xrandr xorg-xsetroot xorg-xprop xcb-util-wm
        # Window Manager & Hotkeys
        bspwm sxhkd
        # Terminal & Shell Utils
        kitty zsh bash-completion curl wget git jq unzip fzf htop btop tree fastfetch neofetch
        # Barra, Lanzador & Compositor
        polybar rofi picom
        # Notificaciones & Capturas
        dunst libnotify scrot maim slop
        # Gestor de fondos de pantalla e imágenes
        feh viewnior
        # Gestor de archivos & thumbnails
        thunar thunar-archive-plugin thunar-volman tumbler ffmpegthumbnailer
        # Red & Bluetooth
        networkmanager network-manager-applet bluetoothbluez bluez-utils blueman
        # Audio (Pipewire stack, pamixer & Pulse utilities)
        pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber pamixer pavucontrol playerctl
        # Fuentes tipográficas
        ttf-jetbrains-mono-nerd ttf-font-awesome ttf-dejavu ttf-liberation noto-fonts
        # Apariencia y motores GTK
        gtk3 gtk4 lxappearance-gtk3 qt5ct qt6ct lxsession polkit-gnome
        # Utilidades del sistema, multimonitor & portapapeles
        autorandr brightnessctl xclip cliphist bc
    )

    log_info "Sincronizando repositorios e instalando paquetes oficiales..."
    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] pacman -S --needed --noconfirm ${PACMAN_PKGS[*]}${CLR_RESET}"
        return 0
    fi

    run_as_root pacman -Sy --needed --noconfirm "${PACMAN_PKGS[@]}"
    log_success "Paquetes oficiales instalados correctamente."
}

install_aur_packages() {
    log_section "3. GESTOR AUR (YAY) Y PAQUETES OPCIONALES"

    # 1. Verificar o instalar yay
    if ! command -v yay &> /dev/null; then
        log_info "AUR Helper 'yay' no detectado. Compilando yay desde AUR..."
        if [ "$DRY_RUN" = true ]; then
            echo -e "${CLR_CYAN}[DRY-RUN] clonar e instalar yay desde git${CLR_RESET}"
        else
            local BUILD_DIR="/tmp/yay-build-$TARGET_USER"
            run_as_user rm -rf "$BUILD_DIR"
            run_as_user git clone https://aur.archlinux.org/yay.git "$BUILD_DIR"
            (cd "$BUILD_DIR" && run_as_user makepkg -si --noconfirm)
            run_as_user rm -rf "$BUILD_DIR"
        fi
    else
        log_info "AUR Helper 'yay' ya está instalado."
    fi

    local AUR_PKGS=(
        catppuccin-gtk-theme-mocha
        papirus-icon-theme
        betterlockscreen
        tdrop
    )

    log_info "Instalando paquetes AUR seleccionados..."
    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] yay -S --needed --noconfirm ${AUR_PKGS[*]}${CLR_RESET}"
        return 0
    fi

    run_as_user yay -S --needed --noconfirm "${AUR_PKGS[@]}" || {
        log_warning "Algunos paquetes AUR fallaron al instalarse, pero la instalación base continuará."
    }
    log_success "Fase de paquetes AUR completada."
}
