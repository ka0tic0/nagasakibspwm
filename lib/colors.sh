#!/usr/bin/env bash
# ==============================================================================
#  LIB/COLORS.SH - Definición de Colores, Registro de Logs y Utilidades Base
# ==============================================================================

# Paleta ANSI inspirada en Catppuccin Mocha
CLR_RESET="\033[0m"
CLR_BOLD="\033[1m"
CLR_RED="\033[38;2;243;139;168m"      # Error / Alerta
CLR_GREEN="\033[38;2;166;227;161m"   # Éxito / OK
CLR_YELLOW="\033[38;2;249;226;175m"  # Advertencia / Info
CLR_BLUE="\033[38;2;137;180;250m"    # Acentos
CLR_MAUVE="\033[38;2;203;166;247m"   # Títulos / Headers
CLR_CYAN="\033[38;2;148;226;213m"    # Subtítulos / Links

# Variables Globales de Usuario y Rutas
TARGET_USER="${SUDO_USER:-$USER}"
USER_HOME=$(eval echo "~$TARGET_USER")
CONFIG_DIR="$USER_HOME/.config"
BIN_DIR="$USER_HOME/.local/bin"
RICE_DIR="$CONFIG_DIR/bspwm/rices"
BACKUP_DIR="$CONFIG_DIR/bspwm/backups"

# Funciones de Logging
log_info() {
    echo -e "${CLR_BLUE}[INFO]${CLR_RESET} $1"
}

log_success() {
    echo -e "${CLR_GREEN}[ÉXITO]${CLR_RESET} $1"
}

log_warning() {
    echo -e "${CLR_YELLOW}[ADVERTENCIA]${CLR_RESET} $1"
}

log_error() {
    echo -e "${CLR_RED}[ERROR]${CLR_RESET} $1"
}

log_section() {
    echo -e "\n${CLR_MAUVE}${CLR_BOLD}=== $1 ===${CLR_RESET}\n"
}

# Ejecutar comando como el usuario normal (no root)
run_as_user() {
    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] su - $TARGET_USER -c \"$*\"${CLR_RESET}"
        return 0
    fi
    if [ "$(id -u)" -eq 0 ] && [ -n "$SUDO_USER" ]; then
        sudo -u "$TARGET_USER" PATH="/usr/local/sbin:/usr/local/bin:/usr/bin:/usr/sbin:/sbin:/bin:$PATH" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u "$TARGET_USER")/bus" "$@"
    else
        "$@"
    fi
}

# Ejecutar comando con privilegios elevados (sudo)
run_as_root() {
    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] sudo $*${CLR_RESET}"
        return 0
    fi
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    else
        sudo "$@"
    fi
}

# Centralizar saneamiento de permisos y propiedad
fix_permissions() {
    local target="${1:-$CONFIG_DIR}"
    if [ "$DRY_RUN" = true ]; then
        echo -e "${CLR_CYAN}[DRY-RUN] chown -R $TARGET_USER:$TARGET_USER $target${CLR_RESET}"
        return 0
    fi
    if [ -d "$target" ] || [ -f "$target" ]; then
        chown -R "$TARGET_USER:$TARGET_USER" "$target" 2>/dev/null || true
    fi
}

# Manejador de errores
handle_error() {
    log_error "Ocurrió un error en la línea $1 al ejecutar el comando '$2'."
    log_warning "Verifica los logs o la conexión a Internet e reintenta."
    exit 1
}
