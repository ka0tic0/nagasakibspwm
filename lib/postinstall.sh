#!/usr/bin/env bash
# ==============================================================================
#  LIB/POSTINSTALL.SH - Backup, Servicios del Sistema y Resumen Final
# ==============================================================================

backup_user_configs() {
    log_section "4. ESTRUCTURA DE DIRECTORIOS Y BACKUP"

    local TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
    local CURRENT_BACKUP="$BACKUP_DIR/$TIMESTAMP"

    log_info "Creando backup de configuraciones existentes en $CURRENT_BACKUP..."
    run_as_user mkdir -p "$CURRENT_BACKUP"

    local CONFIGS_TO_BACKUP=("bspwm" "sxhkd" "polybar" "rofi" "picom" "dunst" "kitty")
    for cfg in "${CONFIGS_TO_BACKUP[@]}"; do
        if [ -d "$CONFIG_DIR/$cfg" ]; then
            run_as_user cp -r "$CONFIG_DIR/$cfg" "$CURRENT_BACKUP/"
            log_info "Backup guardado para $cfg."
        fi
    done

    log_success "Backup completado correctamente."
}

download_wallpapers() {
    log_section "7. DESCARGA DEL REPOSITORIO DE WALLPAPERS"
    local WALL_DIR="$USER_HOME/Pictures/wallpapers"

    if [ ! -d "$WALL_DIR" ]; then
        log_info "Clonando repositorio de fondos de pantalla (dharmx/walls)..."
        run_as_user git clone --depth 1 https://github.com/dharmx/walls.git "$WALL_DIR" || {
            log_warning "No se pudo clonar la colección completa de wallpapers, creando directorio local..."
            run_as_user mkdir -p "$WALL_DIR"
        }
    else
        log_info "Directorio de fondos $WALL_DIR ya existe."
    fi
}

configure_system_services() {
    log_section "8. POST-INSTALACIÓN Y SERVICIOS DEL SISTEMA"

    log_info "Agregando usuario '$TARGET_USER' a grupos del sistema (video, audio, input, storage, optical)..."
    run_as_root usermod -aG video,audio,input,storage,optical "$TARGET_USER" 2>/dev/null || true

    log_info "Habilitando servicios del sistema con systemctl..."
    run_as_root systemctl enable --now NetworkManager 2>/dev/null || true
    run_as_root systemctl enable bluetooth 2>/dev/null || true

    if command -v sddm &>/dev/null; then
        log_info "Habilitando Display Manager (SDDM)..."
        run_as_root systemctl enable sddm 2>/dev/null || true
    fi

    log_info "Configurando PipeWire para el usuario $TARGET_USER..."
    run_as_user systemctl --user enable --now pipewire pipewire-pulse wireplumber 2>/dev/null || true

    fix_permissions "$CONFIG_DIR"
    log_success "Servicios post-instalación configurados."
}

print_final_summary() {
    log_section "9. RESUMEN FINAL Y FINALIZACIÓN"

    echo -e "${CLR_GREEN}${CLR_BOLD}🎉 ¡INSTALACIÓN Y CONFIGURACIÓN COMPLETADA CON ÉXITO! 🎉${CLR_RESET}\n"
    echo -e "${CLR_MAUVE}Resumen de Componentes & Novedades:${CLR_RESET}"
    echo -e "  - ${CLR_CYAN}Motor Multi-Rice:${CLR_RESET} 11 Temas completos con Sincronización GTK, Iconos y Cursor."
    echo -e "  - ${CLR_CYAN}Atajos Nuevos (sxhkd):${CLR_RESET}"
    echo -e "    * Super + p                : Selector Interactivo de Rices"
    echo -e "    * Super + b                : Fondo de Pantalla Aleatorio"
    echo -e "    * Super + Shift + w        : Selector Visual de Wallpaper en Rofi"
    echo -e "    * Super + Shift + m        : Gestor Multimonitor (Extender/Duplicar)"
    echo -e "    * Super + a                : Conmutador de Audio Pipewire"
    echo -e "    * Super + u / m / c        : Scratchpads (Terminal / Música / Calculadora)"
    echo -e "  - ${CLR_CYAN}Diagnóstico:${CLR_RESET} Ejecuta ${CLR_YELLOW}bspwm-healthcheck${CLR_RESET} para verificar la salud del sistema."
    echo -e "\n${CLR_YELLOW}Recuerda reiniciar la sesión para aplicar todos los cambios en SDDM y Pipewire.${CLR_RESET}\n"
}
