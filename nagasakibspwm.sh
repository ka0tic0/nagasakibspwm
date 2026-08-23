#!/usr/bin/env bash
# ==============================================================================
#  ARCH LINUX BSPWM AUTOMATED INSTALLER & CONFIGURATION SCRIPT (v0.8 Refactored)
#  Aesthetics: Catppuccin Mocha & 11 Japanese Multi-Rices
# ==============================================================================

# Detener ejecucion en caso de error no controlado
set -e

# Obtener directorio del script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Cargar Módulos de la Librería lib/
if [ -d "$SCRIPT_DIR/lib" ]; then
    source "$SCRIPT_DIR/lib/colors.sh"
    source "$SCRIPT_DIR/lib/packages.sh"
    source "$SCRIPT_DIR/lib/rices.sh"
    source "$SCRIPT_DIR/lib/scripts.sh"
    source "$SCRIPT_DIR/lib/postinstall.sh"
else
    echo "[ERROR] El directorio '$SCRIPT_DIR/lib' no fue encontrado."
    exit 1
fi

trap 'handle_error $LINENO "$BASH_COMMAND"' ERR

# Parsing de argumentos CLI
DRY_RUN=false
HEALTHCHECK_ONLY=false
BACKUP_ONLY=false

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --dry-run) DRY_RUN=true; shift ;;
        --healthcheck) HEALTHCHECK_ONLY=true; shift ;;
        --backup-only) BACKUP_ONLY=true; shift ;;
        --help|-h)
            echo "Uso: $0 [OPCIONES]"
            echo "  --dry-run      Simula la ejecución sin realizar cambios en el sistema."
            echo "  --healthcheck  Ejecuta el diagnóstico de rendimiento y estado del entorno."
            echo "  --backup-only  Realiza un respaldo de las configuraciones actuales."
            echo "  --help, -h     Muestra este mensaje de ayuda."
            exit 0
            ;;
        *) echo "Opción desconocida: $1"; exit 1 ;;
    esac
done

if [ "$HEALTHCHECK_ONLY" = true ]; then
    if [ -f "$BIN_DIR/bspwm-healthcheck" ]; then
        "$BIN_DIR/bspwm-healthcheck"
    else
        log_error "El script de diagnóstico bspwm-healthcheck no se encuentra instalado aún."
    fi
    exit 0
fi

if [ "$BACKUP_ONLY" = true ]; then
    backup_user_configs
    exit 0
fi

# Banner Inicial
log_section "ARCH LINUX BSPWM AUTOMATED INSTALLER v0.8"
log_info "Usuario destino: $TARGET_USER"
log_info "Directorio home: $USER_HOME"
[ "$DRY_RUN" = true ] && log_warning "MODO DRY-RUN ACTIVADO: No se aplicarán cambios reales en el sistema."

# 1. VERIFICACIONES INICIALES
log_section "1. VERIFICACIÓN INICIAL"
if [ "$(id -u)" -eq 0 ] && [ -z "$SUDO_USER" ]; then
    log_error "No ejecutes este script directamente como root puro sin SUDO_USER."
    exit 1
fi

if ! curl -s --connect-timeout 2 https://archlinux.org >/dev/null 2>&1; then
    log_warning "No se pudo conectar a archlinux.org, continuando bajo verificación del gestor de paquetes."
fi

# 2. INSTALACIÓN DE PAQUETES
install_official_packages
install_aur_packages

# 4. BACKUP DE CONFIGURACIONES EXISTENTES
backup_user_configs

# 5. MOTOR MULTI-RICE GLOBAL
setup_rices_engine

# 6. CONFIGURACIÓN DE SCRIPTS Y APPLETS ROFI
setup_custom_scripts

# 7. DESCARGA DE WALLPAPERS
download_wallpapers

# 8. POST-INSTALACIÓN Y SERVICIOS
configure_system_services

# 9. RESUMEN FINAL
print_final_summary
