#! /usr/bin/env bash


# --- 1. Evitar cargarlo dos veces ---
[[ -n "${_LOGGER_SOURCED:-}" ]] && return 0
_LOGGER_SOURCED=1

# --- 2. Configuracion ---
_LOG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${LOG_DIR:-$_LOG_ROOT/logs}"
LOG_FILE="${LOG_FILE:-$LOG_DIR/lab.jsonl}"
LOG_LEVEL="${LOG_LEVEL:-INFO}"
LOG_LEVEL="${LOG_LEVEL^^}"

# --- 3. Tablas por nivel ---
declare -gA _LOG_PRIO=([DEBUG]=0 [INFO]=1 [OK]=1 [WARN]=2 [ERROR]=3)
declare -gA _LOG_ICON=([DEBUG]="🔍" [INFO]="ℹ️ " [OK]="✅" [WARN]="⚠️ " [ERROR]="❌")
declare -gA _LOG_COLOR=(
    [DEBUG]=$'\e[90m' [INFO]=$'\e[36m' [OK]=$'\e[32m'
    [WARN]=$'\e[33m'  [ERROR]=$'\e[1;31m'
)

# --- 4. Validaciones ---
if [[ -z "${_LOG_PRIO[$LOG_LEVEL]:-}" ]]; then
    printf 'logger: LOG_LEVEL "%s" no existe, se usara INFO\n' "$LOG_LEVEL" >&2
    LOG_LEVEL=INFO
fi

if ! { mkdir -p "$(dirname "$LOG_FILE")" && : >> "$LOG_FILE"; } 2>/dev/null; then
    printf 'logger: no puedo escribir en %s, solo mostrare en pantalla\n' "$LOG_FILE" >&2
    LOG_FILE=/dev/null
fi

# --- 5. Limpiar el texto: cada log ocupa una sola linea ---
_log_limpiar() {
    local s=$1
    s=${s//$'\n'/\\n}        # salto de linea -> \n escrito como texto
    s=${s//[[:cntrl:]]/ }    # otros caracteres de control -> espacio
    printf '%s' "$s"
}

# --- 6. Funcion central: todas las demas la llaman ---
_log() {
    local level=$1
    shift
    local msg="$*"

    if (( ${_LOG_PRIO[$level]} < ${_LOG_PRIO[$LOG_LEVEL]:-1} )); then
        return 0
    fi

    local ts
    printf -v ts '%(%Y-%m-%dT%H:%M:%S%z)T' -1

    local src="${BASH_SOURCE[2]:-shell}"
    src="${src##*/}"
    local line="${BASH_LINENO[1]:-0}"

    # Pantalla (stderr)
    local color="" reset=""
    if [[ -t 2 && -z "${NO_COLOR:-}" ]]; then
        color="${_LOG_COLOR[$level]}"
        reset=$'\e[0m'
    fi
    printf '%s%s [%-5s] %s%s\n' \
        "$color" "${_LOG_ICON[$level]}" "$level" "$msg" "$reset" >&2

    # Archivo (texto)
    printf '%s [%-5s] %s:%d (pid %d) %s\n' \
        "$ts" "$level" "$src" "$line" "$$" \
        "$(_log_limpiar "$msg")" >> "$LOG_FILE"
}

# --- 7. Funciones publicas ---
log_debug() { _log DEBUG "$@"; }
log_info()  { _log INFO  "$@"; }
log_ok()    { _log OK    "$@"; }
log_warn()  { _log WARN  "$@"; }
log_error() { _log ERROR "$@"; }
