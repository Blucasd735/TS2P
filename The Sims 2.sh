#!/bin/bash
# PORTMASTER: sims2, The Sims 2.sh

if [ -z "${BASH_VERSION:-}" ] && [ -z "${SIMS2_REEXEC:-}" ] && command -v bash >/dev/null 2>&1; then
    SIMS2_REEXEC=1
    export SIMS2_REEXEC
    exec bash +o posix "$0" "$@"
fi

SCRIPT_SELF="$(readlink -f -- "$0" 2>/dev/null || true)"
case "$SCRIPT_SELF" in
    /*) SCRIPT_DIR="${SCRIPT_SELF%/*}" ;;
    *)
        case "$0" in
            */*) _sdir="${0%/*}" ;;
            *) _sdir="." ;;
        esac
        SCRIPT_DIR="$(CDPATH= cd -- "$_sdir" && pwd -P 2>/dev/null || pwd)"
        ;;
esac

# Locate PortMaster controlfolder across ArkOS, ROCKNIX, JELOS, muOS and Knulli.
controlfolder=""
for pm_dir in \
    "${XDG_DATA_HOME:-$HOME/.local/share}/PortMaster" \
    "/opt/system/Tools/PortMaster" \
    "/opt/tools/PortMaster" \
    "/mnt/mmc/MUOS/PortMaster" \
    "/mnt/sdcard/MUOS/PortMaster" \
    "/mnt/union/MUOS/PortMaster" \
    "/roms/ports/PortMaster" \
    "/roms2/ports/PortMaster"
do
    if [ -d "$pm_dir" ] && [ -f "$pm_dir/control.txt" ]; then
        controlfolder="$pm_dir"
        break
    fi
done

if [ -n "${BASH_VERSION:-}" ] && [ -n "$controlfolder" ] && [ -f "$controlfolder/control.txt" ]; then
    export controlfolder
    . "$controlfolder/control.txt" 2>/dev/null || true
    set +e
    if [ -n "${CFW_NAME:-}" ] && [ -f "$controlfolder/mod_${CFW_NAME}.txt" ]; then
        . "$controlfolder/mod_${CFW_NAME}.txt" 2>/dev/null || true
        set +e
    fi
    if command -v get_controls >/dev/null 2>&1; then
        get_controls 2>/dev/null || true
        set +e
    fi
    if [ -n "${sdl_controllerconfig:-}" ] && [ -z "${SDL_GAMECONTROLLERCONFIG:-}" ]; then
        export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"
    fi
    [ -n "${DISPLAY_WIDTH:-}" ] && export DISPLAY_WIDTH
    [ -n "${DISPLAY_HEIGHT:-}" ] && export DISPLAY_HEIGHT
    if [ -n "${PM_PIPE:-}" ] && [ -p "$PM_PIPE" ] && command -v PortMasterDialogExit >/dev/null 2>&1; then
        PortMasterDialogExit 2>/dev/null || true
    fi
fi

# Locate GAMEDIR dynamically
is_sims2_dir() {
    [ -d "$1" ] || return 1
    [ -f "$1/sims2" ] || [ -f "$1/disc/default.xbe" ] || [ -f "$1/disc/DEFAULT.XBE" ] || [ -d "$1/disc" ] || [ -d "$1/gamedata" ]
}

GAMEDIR=""
for _pm_parent in \
    "$SCRIPT_DIR" \
    "$SCRIPT_DIR/.." \
    "$SCRIPT_DIR/../.." \
    "${directory:+/$directory/ports}" \
    "${directory:+/$directory/ROMS/Ports}" \
    "/mnt/union/ports" \
    "/mnt/sdcard/ports" \
    "/mnt/mmc/ports" \
    "/mnt/union/ROMS/Ports" \
    "/mnt/sdcard/ROMS/Ports" \
    "/mnt/mmc/ROMS/Ports" \
    "/storage/roms/ports" \
    "/userdata/roms/ports" \
    "/roms/ports" \
    "/roms2/ports"
do
    [ -n "$_pm_parent" ] || continue
    for _pm_root in "$_pm_parent" "$_pm_parent/.ports" "$_pm_parent/ports"; do
        if is_sims2_dir "$_pm_root/sims2"; then
            GAMEDIR="$(CDPATH= cd -- "$_pm_root/sims2" && pwd -P 2>/dev/null || echo "$_pm_root/sims2")"
            break 2
        fi
    done
done

if [ -z "$GAMEDIR" ] || ! cd -- "$GAMEDIR"; then
    _err_msg="[launcher] ERRO: pasta 'sims2' nao encontrada (SCRIPT_DIR=$SCRIPT_DIR PWD=$(pwd))"
    printf '%s\n' "$_err_msg" > "$SCRIPT_DIR/sims2_launcher_error.log" 2>/dev/null || true
    printf '%s\n' "$_err_msg" > "/tmp/sims2_launcher_error.log" 2>/dev/null || true
    sync
    sleep 3
    exit 1
fi

export SIMS2_GAMEDIR="$GAMEDIR"
LOG="$GAMEDIR/log.txt"
: > "$LOG"
{
    echo "[launcher] starting sims2 (pwd=$(pwd) script_dir=$SCRIPT_DIR cfw=${CFW_NAME:-unknown} controlfolder=${controlfolder:-none})"
    uname -a 2>/dev/null || true
    ls -la "$GAMEDIR/sims2" 2>&1 || true
    head -c 20 "$GAMEDIR/sims2" 2>/dev/null | od -An -tx1 || true
} >> "$LOG"
sync

TMP_BIN=""
TMP_EXTRACT=""
TMP_UI=""
RESOLVED_BIN=""
RESOLVED_TMP=""
prepare_exec() {
    _pe_src="$1"
    _pe_tmp="$2"
    RESOLVED_BIN="$_pe_src"
    RESOLVED_TMP=""
    chmod +x "$_pe_src" 2>/dev/null || true
    if [ ! -x "$_pe_src" ]; then
        cp "$_pe_src" "$_pe_tmp" && chmod +x "$_pe_tmp"
        RESOLVED_BIN="$_pe_tmp"
        RESOLVED_TMP="$_pe_tmp"
    fi
}

cleanup() {
    for _tf in "$TMP_BIN" "$TMP_EXTRACT" "$TMP_UI"; do
        if [ -n "$_tf" ] && [ -f "$_tf" ]; then
            rm -f "$_tf" 2>/dev/null || true
        fi
    done
    if command -v pm_finish >/dev/null 2>&1; then
        pm_finish 2>/dev/null || true
    fi
}
trap cleanup EXIT INT TERM

echo "[launcher] display env=${DISPLAY_WIDTH:-auto}x${DISPLAY_HEIGHT:-auto} wayland=${WAYLAND_DISPLAY:-none} x11=${DISPLAY:-none}" >> "$LOG"

game_ready() {
    ( [ -f "$GAMEDIR/disc/default.xbe" ] || [ -f "$GAMEDIR/disc/DEFAULT.XBE" ] ) && \
    ( [ -d "$GAMEDIR/disc/DATA" ] || [ -d "$GAMEDIR/disc/data" ] ) && \
    ( [ -d "$GAMEDIR/disc/movies" ] || [ -d "$GAMEDIR/disc/MOVIES" ] )
}

if ! game_ready; then
    EXTRACT_SRC="$GAMEDIR/runtime/nxextract/sims2-extract"
    UI_SRC="$GAMEDIR/runtime/nxextract/nxextract-ui"
    if [ ! -f "$EXTRACT_SRC" ]; then
        echo "[launcher] ERRO: $GAMEDIR/disc/default.xbe e extrator NXExtract nao encontrados." >> "$LOG"
        sync
        sleep 3
        exit 1
    fi
    prepare_exec "$EXTRACT_SRC" "/tmp/sims2-extract_r36s"
    EXTRACT_BIN="$RESOLVED_BIN"
    TMP_EXTRACT="$RESOLVED_TMP"
    UI_BIN=""
    if [ -f "$UI_SRC" ]; then
        prepare_exec "$UI_SRC" "/tmp/nxextract-ui_r36s"
        UI_BIN="$RESOLVED_BIN"
        TMP_UI="$RESOLVED_TMP"
    fi

    echo "[launcher] disc/ incomplete; cleaning orphan tmp and running NXExtract..." >> "$LOG"
    rm -rf "$GAMEDIR/disc.nxextract.tmp" 2>/dev/null || true
    {
        ls -la "$EXTRACT_SRC" "$UI_SRC" 2>&1 || true
        head -c 20 "$EXTRACT_SRC" 2>/dev/null | od -An -tx1 || true
        head -c 20 "$UI_SRC" 2>/dev/null | od -An -tx1 || true
        echo "[launcher] EXTRACT_BIN=$EXTRACT_BIN UI_BIN=${UI_BIN:-none}"
    } >> "$LOG"
    sync
    if [ -n "$UI_BIN" ]; then
        "$EXTRACT_BIN" --game-dir "$GAMEDIR" --ui "$UI_BIN" --title "THE SIMS 2" --version "XBOX USA" >> "$LOG" 2>&1
    else
        "$EXTRACT_BIN" --game-dir "$GAMEDIR" --title "THE SIMS 2" --version "XBOX USA" >> "$LOG" 2>&1
    fi
    EX_RET=$?
    if [ "$EX_RET" -eq 126 ]; then
        echo "[launcher] noexec detected on NXExtract (exit 126), copying to /tmp" >> "$LOG"
        if [ -z "$TMP_EXTRACT" ]; then
            cp "$EXTRACT_SRC" "/tmp/sims2-extract_r36s" && chmod +x "/tmp/sims2-extract_r36s"
            EXTRACT_BIN="/tmp/sims2-extract_r36s"
            TMP_EXTRACT="/tmp/sims2-extract_r36s"
        fi
        if [ -f "$UI_SRC" ] && [ -z "$TMP_UI" ]; then
            cp "$UI_SRC" "/tmp/nxextract-ui_r36s" && chmod +x "/tmp/nxextract-ui_r36s"
            UI_BIN="/tmp/nxextract-ui_r36s"
            TMP_UI="/tmp/nxextract-ui_r36s"
        fi
        if [ -n "$UI_BIN" ]; then
            "$EXTRACT_BIN" --game-dir "$GAMEDIR" --ui "$UI_BIN" --title "THE SIMS 2" --version "XBOX USA" >> "$LOG" 2>&1
        else
            "$EXTRACT_BIN" --game-dir "$GAMEDIR" --title "THE SIMS 2" --version "XBOX USA" >> "$LOG" 2>&1
        fi
        EX_RET=$?
    fi
    if [ "$EX_RET" -ne 0 ] || ! game_ready; then
        echo "[launcher] ERRO: NXExtract falhou (exit=$EX_RET). Verifique gamedata/ e log.txt." >> "$LOG"
        sync
        sleep 3
        exit 1
    fi
fi

mkdir -p "$GAMEDIR/cache/mesa" "$GAMEDIR/cache/progbin" "$GAMEDIR/config" "$GAMEDIR/save"
ulimit -c 0 2>/dev/null || true

export XDG_CACHE_HOME="$GAMEDIR/cache"
export MESA_SHADER_CACHE_DIR="$GAMEDIR/cache/mesa"
export RECOMP_PROG_CACHE="$GAMEDIR/cache/progcache.bin"
export RECOMP_PROG_SEED="$GAMEDIR/progcache_seed.bin"
unset SDL_AUDIODRIVER 2>/dev/null || true

prepare_exec "$GAMEDIR/sims2" "/tmp/sims2_r36s"
TMP_BIN="$RESOLVED_TMP"

if command -v pm_platform_helper >/dev/null 2>&1; then
    pm_platform_helper "$RESOLVED_BIN" 2>/dev/null || true
fi

echo "[launcher] executing $RESOLVED_BIN" >> "$LOG"
sync

"$RESOLVED_BIN" >> "$LOG" 2>&1
RET=$?

if [ "$RET" -eq 126 ] && [ -z "$TMP_BIN" ]; then
    echo "[launcher] noexec detected (exit 126), copying binary to /tmp/sims2_r36s" >> "$LOG"
    cp "$GAMEDIR/sims2" "/tmp/sims2_r36s" && chmod +x "/tmp/sims2_r36s"
    TMP_BIN="/tmp/sims2_r36s"
    "$TMP_BIN" >> "$LOG" 2>&1
    RET=$?
fi

echo "[launcher] exit code: $RET" >> "$LOG"
if [ "$RET" -ge 128 ]; then
    echo "[launcher] fatal signal ($RET), dmesg tail:" >> "$LOG"
    dmesg 2>/dev/null | tail -n 30 >> "$LOG" || true
fi
sync
exit "$RET"
