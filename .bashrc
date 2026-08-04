# ============================================================
# RexSmartOS — .bashrc (Main Engine)
# Custom OS Experience Layer for Termux Android
# Requires  : bash, curl atau wget
# Optional  : termux-api (info baterai)
# ============================================================

# ── Load Configuration ───────────────────────────────────────
[ -f "$HOME/.rexrc" ] && source "$HOME/.rexrc"

# Buat direktori runtime jika belum ada
mkdir -p "${REX_HOME:-$HOME/.rex}/plugins"

# ── Color Palette ────────────────────────────────────────────
C_RED=$'\033[0;31m'
C_GREEN=$'\033[0;32m'
C_YELLOW=$'\033[1;33m'
C_CYAN=$'\033[0;36m'
C_WHITE=$'\033[1;37m'
C_DIM=$'\033[2m'
C_BOLD=$'\033[1m'
C_RESET=$'\033[0m'

# ============================================================
# REX OS BOOT LOGO
# ============================================================
_rex_logo() {
    printf "${C_CYAN}${C_BOLD}"
    printf '  ██████╗ ███████╗██╗  ██╗\n'
    printf '  ██╔══██╗██╔════╝╚██╗██╔╝\n'
    printf '  ██████╔╝█████╗   ╚███╔╝ \n'
    printf '  ██╔══██╗██╔══╝   ██╔██╗ \n'
    printf '  ██║  ██║███████╗██╔╝ ██╗\n'
    printf '  ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝\n'
    printf "${C_WHITE}"
    printf '   ╔═╗╔╦╗╔═╗╦═╗╔╦╗╔═╗╔═╗ \n'
    printf '   ╚═╗║║║╠═╣╠╦╝ ║ ║ ║╚═╗ \n'
    printf '   ╚═╝╩ ╩╩ ╩╩╚═ ╩ ╚═╝╚═╝ \n'
    printf "${C_RESET}\n"
    printf "  ${C_DIM}Custom Termux Environment  ·  v%s${C_RESET}\n\n" "${REX_VERSION:-1.0}"
}

# ── Boot Animation ────────────────────────────────────────────
_rex_spinner() {
    local msg="$1"
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local total=15 i
    for ((i = 0; i < total; i++)); do
        printf "\r  ${C_CYAN}%s${C_RESET}  %s..." \
            "${frames[$((i % ${#frames[@]}))]}" "$msg"
        sleep 0.06
    done
    printf "\r  ${C_GREEN}✔${C_RESET}  %-45s\n" "$msg"
}

# ============================================================
# SYSTEM DETECTION
# ============================================================
_rex_sysinfo() {
    # Device model
    local device
    device=$(getprop ro.product.model 2>/dev/null)
    [ -z "$device" ] && device=$(grep -m1 "Hardware" /proc/cpuinfo 2>/dev/null \
        | awk -F': ' '{print $2}')
    [ -z "$device" ] && device="Android Device"

    # Android version
    local android
    android=$(getprop ro.build.version.release 2>/dev/null || echo "Unknown")

    # Kernel
    local kernel
    kernel=$(uname -r 2>/dev/null || echo "Unknown")

    # Shell
    local shell_bin="${SHELL##*/}"
    local shell_ver
    shell_ver=$(bash --version 2>/dev/null \
        | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
    local shell_info="${shell_bin}${shell_ver:+ (v${shell_ver})}"

    # RAM
    local ram_total ram_free
    ram_total=$(awk '/MemTotal/{printf "%.0f", $2/1024}' /proc/meminfo 2>/dev/null)
    ram_free=$(awk '/MemAvailable/{printf "%.0f", $2/1024}' /proc/meminfo 2>/dev/null)
    local ram_info="${ram_free} MB free / ${ram_total} MB"

    # Storage (Termux home)
    local storage
    storage=$(df -h "$HOME" 2>/dev/null | awk 'NR==2{print $4" free / "$2}')
    [ -z "$storage" ] && storage="Unknown"

    # Battery — butuh termux-api
    local battery="N/A (install termux-api)"
    if command -v termux-battery-status &>/dev/null; then
        local bpct
        bpct=$(termux-battery-status 2>/dev/null \
            | grep '"percentage"' | grep -oE '[0-9]+')
        [ -n "$bpct" ] && battery="${bpct}%"
    fi

    # IP address
    local ip
    ip=$(ip -4 route get 8.8.8.8 2>/dev/null | grep -oP 'src \K\S+')
    [ -z "$ip" ] && ip=$(hostname -I 2>/dev/null | awk '{print $1}')
    [ -z "$ip" ] && ip="Not connected"

    # Date
    local datetime
    datetime=$(date "+%a %d %b %Y  %H:%M")

    # Uptime
    local uptime_str
    if [ -f /proc/uptime ]; then
        local sec d h m
        sec=$(awk '{printf "%d",$1}' /proc/uptime)
        d=$((sec/86400))
        h=$(( (sec%86400)/3600 ))
        m=$(( (sec%3600)/60 ))
        uptime_str="${d}d ${h}h ${m}m"
    else
        uptime_str=$(uptime -p 2>/dev/null || echo "Unknown")
    fi

    # ── Tabel info ───────────────────────────────────────────
    local sep="${C_DIM}  ──────────────────────────────────────────${C_RESET}"
    printf "%s\n" "$sep"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Device"   "$device"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Android"  "v${android}"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Kernel"   "$kernel"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Shell"    "$shell_info"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "RAM"      "$ram_info"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Storage"  "$storage"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Battery"  "$battery"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "IP"       "$ip"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Date"     "$datetime"
    printf "  ${C_CYAN}%-10s${C_RESET}  %s\n" "Uptime"   "$uptime_str"
    printf "%s\n" "$sep"
}

# ── Boot Sequence ─────────────────────────────────────────────
_rex_boot() {
    clear
    _rex_logo
    _rex_spinner "Loading RexSmartOS core"
    _rex_spinner "Initializing shell environment"
    _rex_spinner "Running system diagnostics"
    printf "\n"
    _rex_sysinfo
    printf "\n  ${C_DIM}Type ${C_RESET}${C_WHITE}rexos-help${C_RESET}"
    printf "${C_DIM} to see available commands.${C_RESET}\n\n"
}

# Jalankan boot hanya sekali per sesi interaktif
if [[ $- == *i* ]] && [[ -z "$_REX_BOOTED" ]]; then
    export _REX_BOOTED=1
    _rex_boot
fi

# ============================================================
# COMMAND ENGINE
# ============================================================

rexos-help() {
    printf "\n"
    printf "  ${C_CYAN}${C_BOLD}╔══════════════════════════════════════╗${C_RESET}\n"
    printf "  ${C_CYAN}${C_BOLD}║         RexSmartOS Commands          ║${C_RESET}\n"
    printf "  ${C_CYAN}${C_BOLD}╚══════════════════════════════════════╝${C_RESET}\n"
    printf "\n"
    printf "  ${C_WHITE}System${C_RESET}\n"
    printf "    ${C_GREEN}rexos-help${C_RESET}              Tampilkan menu ini\n"
    printf "    ${C_GREEN}rexos-checkupdate${C_RESET}       Cek update OS\n"
    printf "    ${C_GREEN}rexos-upgrade${C_RESET}           Upgrade RexSmartOS\n"
    printf "\n"
    printf "  ${C_WHITE}Plugin${C_RESET}\n"
    printf "    ${C_GREEN}plugin install${C_RESET} <name>   Install plugin\n"
    printf "    ${C_GREEN}plugin remove${C_RESET} <name>    Hapus plugin\n"
    printf "    ${C_GREEN}plugin list${C_RESET}             Daftar plugin terpasang\n"
    printf "\n"
    printf "  ${C_DIM}%s v%s  —  %s${C_RESET}\n\n" \
        "${REX_NAME}" "${REX_VERSION}" "${REX_REPO}"
}

# ============================================================
# UPDATE ENGINE
# ============================================================

# Internal: deteksi downloader (curl / wget)
_rex_dl_init() {
    if command -v curl &>/dev/null; then
        _REX_DL="curl"
    elif command -v wget &>/dev/null; then
        _REX_DL="wget"
    else
        printf "  ${C_RED}✘${C_RESET}  Tidak ada downloader.\n"
        printf "     Pasang dengan: ${C_WHITE}pkg install curl${C_RESET}\n\n"
        return 1
    fi
}

# Internal: fetch URL → stdout atau file
_rex_fetch() {
    local url="$1" out="$2"
    if [ "$_REX_DL" = "curl" ]; then
        if [ -n "$out" ]; then
            curl -fsSL "$url" -o "$out" 2>/dev/null
        else
            curl -fsSL "$url" 2>/dev/null
        fi
    else
        if [ -n "$out" ]; then
            wget -qO "$out" "$url" 2>/dev/null
        else
            wget -qO- "$url" 2>/dev/null
        fi
    fi
}

rexos-checkupdate() {
    printf "\n  ${C_CYAN}Memeriksa update...${C_RESET}\n\n"
    _rex_dl_init || return 1

    local latest
    latest=$(_rex_fetch "${REX_UPDATE_URL}" 2>/dev/null | tr -d '[:space:]')

    if [ -z "$latest" ]; then
        printf "  ${C_YELLOW}!${C_RESET}  Tidak dapat menghubungi server update.\n"
        printf "     Periksa koneksi internet.\n\n"
        return 1
    fi

    printf "  %-20s  ${C_WHITE}%s${C_RESET}\n" "Versi saat ini"  "${REX_VERSION}"
    printf "  %-20s  ${C_WHITE}%s${C_RESET}\n" "Versi terbaru"   "${latest}"
    printf "\n"

    if [ "$latest" = "$REX_VERSION" ]; then
        printf "  ${C_GREEN}✔${C_RESET}  RexSmartOS sudah versi terbaru.\n\n"
    else
        printf "  ${C_YELLOW}★${C_RESET}  Update tersedia!\n"
        printf "     Jalankan ${C_WHITE}rexos-upgrade${C_RESET} untuk pasang v%s.\n\n" "$latest"
    fi
}

rexos-upgrade() {
    printf "\n  ${C_CYAN}Memulai upgrade RexSmartOS...${C_RESET}\n\n"
    _rex_dl_init || return 1

    local tmp_rc="/tmp/rex_new_bashrc"
    local tmp_cfg="/tmp/rex_new_rexrc"

    # Backup file saat ini
    printf "  ${C_DIM}Membuat backup...${C_RESET}\n"
    cp "$HOME/.bashrc" "$HOME/.bashrc.bak" 2>/dev/null \
        && printf "  ${C_GREEN}✔${C_RESET}  .bashrc  →  .bashrc.bak\n"
    cp "$HOME/.rexrc" "$HOME/.rexrc.bak" 2>/dev/null \
        && printf "  ${C_GREEN}✔${C_RESET}  .rexrc   →  .rexrc.bak\n"

    printf "\n  ${C_DIM}Mengunduh file baru...${C_RESET}\n"
    _rex_fetch "${REX_REPO}/.bashrc" "$tmp_rc"
    _rex_fetch "${REX_REPO}/.rexrc"  "$tmp_cfg"

    # Validasi & terapkan
    if [ -s "$tmp_rc" ] && [ -s "$tmp_cfg" ]; then
        cp "$tmp_rc"  "$HOME/.bashrc"
        cp "$tmp_cfg" "$HOME/.rexrc"
        rm -f "$tmp_rc" "$tmp_cfg"
        printf "  ${C_GREEN}✔${C_RESET}  Upgrade selesai!\n"
        printf "\n  ${C_DIM}Restart Termux atau jalankan:${C_RESET} "
        printf "${C_WHITE}source ~/.bashrc${C_RESET}\n\n"
    else
        rm -f "$tmp_rc" "$tmp_cfg"
        printf "  ${C_RED}✘${C_RESET}  Download gagal. Tidak ada perubahan.\n"
        printf "  ${C_DIM}Backup tersedia: .bashrc.bak  .rexrc.bak${C_RESET}\n\n"
    fi
}

# ============================================================
# PLUGIN ENGINE
# ============================================================

# ============================================================
# PLUGIN ENGINE v2
# GitHub index.json based
# ============================================================

plugin() {
    local action="$1"
    local name="$2"

    local plugin_dir="${REX_PLUGIN_DIR:-${REX_HOME}/plugins}"
    local index="${REX_PLUGIN_INDEX}"
    local repo="${REX_PLUGIN_BASE}"

    case "$action" in

        # ----------------------------------------------------
        # SEARCH PLUGIN STORE
        # ----------------------------------------------------
        search)

            _rex_dl_init || return 1

            printf "\n"
            printf "  ${C_CYAN}${C_BOLD}╔══════════════════════════════╗${C_RESET}\n"
            printf "  ${C_CYAN}${C_BOLD}║     RexSmartOS Plugin Store  ║${C_RESET}\n"
            printf "  ${C_CYAN}${C_BOLD}╚══════════════════════════════╝${C_RESET}\n\n"


            local data

            data=$(_rex_fetch "$index")

            if [ -z "$data" ]; then
                printf "  ${C_RED}✘${C_RESET} Tidak bisa mengambil index plugin.\n\n"
                return 1
            fi


            echo "$data" | jq -r '
            .plugins[] |
            "  \(.name)\n   Version : \(.version)\n   Author  : \(.author)\n   \(.description)\n"
            '

            ;;


        # ----------------------------------------------------
        # LIST INSTALLED PLUGIN
        # ----------------------------------------------------
        list)

            printf "\n"
            printf "  ${C_CYAN}${C_BOLD}Installed Plugins${C_RESET}\n"
            printf "  ${C_DIM}────────────────────${C_RESET}\n"


            local found=0


            for dir in "$plugin_dir"/*; do

                [ -d "$dir" ] || continue

                local info="$dir/info.json"

                if [ -f "$info" ]; then

                    printf "\n"
                    printf "  ${C_GREEN}✔${C_RESET} %s\n" \
                    "$(jq -r '.name' "$info")"

                    printf "    Version : %s\n" \
                    "$(jq -r '.version' "$info")"

                else

                    printf "\n"
                    printf "  ${C_GREEN}✔${C_RESET} %s\n" \
                    "$(basename "$dir")"

                fi

                found=1

            done


            [ "$found" -eq 0 ] && \
            printf "  ${C_DIM}Belum ada plugin.${C_RESET}\n"


            printf "\n"

        ;;


        # ----------------------------------------------------
        # INSTALL PLUGIN
        # ----------------------------------------------------
        install)

            if [ -z "$name" ]; then
                printf "  Usage: plugin install <name>\n"
                return 1
            fi


            _rex_dl_init || return 1


            mkdir -p "$plugin_dir"


            local data
            data=$(_rex_fetch "$index")


            if [ -z "$data" ]; then
                printf "  ${C_RED}✘${C_RESET} Index gagal dibaca.\n"
                return 1
            fi


            local path
            path=$(echo "$data" | jq -r \
            --arg n "$name" \
            '.plugins[] | select(.name==$n) | .path')


            local main
            main=$(echo "$data" | jq -r \
            --arg n "$name" \
            '.plugins[] | select(.name==$n) | .main')


            if [ -z "$path" ] || [ "$path" = "null" ]; then

                printf "  ${C_RED}✘${C_RESET} Plugin tidak ditemukan.\n"
                return 1

            fi


            local target="${plugin_dir}/${name}"

            mkdir -p "$target"


            printf "\n"
            printf "  Installing ${C_WHITE}%s${C_RESET}\n\n" "$name"


            _rex_fetch \
            "${repo}/${path}/${main}" \
            "${target}/${main}"


            _rex_fetch \
            "${repo}/${path}/info.json" \
            "${target}/info.json"



            if [ -s "${target}/${main}" ]; then

                chmod +x "${target}/${main}"


                cat > "${target}/.installed" <<EOF
source=PluginRexOS
plugin=$name
installed=$(date)
EOF


                printf "  ${C_GREEN}✔${C_RESET} Plugin berhasil dipasang.\n"

            else

                rm -rf "$target"

                printf "  ${C_RED}✘${C_RESET} Install gagal.\n"

            fi


            printf "\n"

        ;;


        # ----------------------------------------------------
        # UNINSTALL
        # ----------------------------------------------------
        uninstall)

            if [ -z "$name" ]; then
                printf "  Usage: plugin uninstall <name>\n"
                return 1
            fi


            local target="${plugin_dir}/${name}"


            if [ -d "$target" ]; then

                rm -rf "$target"

                printf "\n"
                printf "  ${C_GREEN}✔${C_RESET} Plugin '%s' dihapus.\n\n" "$name"

            else

                printf "\n"
                printf "  ${C_YELLOW}!${C_RESET} Plugin tidak ditemukan.\n\n"

            fi

        ;;


        # ----------------------------------------------------
        # REINSTALL
        # ----------------------------------------------------
        reinstall)

            if [ -z "$name" ]; then
                printf "  Usage: plugin reinstall <name>\n"
                return 1
            fi


            plugin uninstall "$name"

            sleep 1

            plugin install "$name"

        ;;


        *)

            printf "\n"
            printf "  ${C_YELLOW}Usage:${C_RESET}\n"
            printf "    plugin search\n"
            printf "    plugin list\n"
            printf "    plugin install <name>\n"
            printf "    plugin uninstall <name>\n"
            printf "    plugin reinstall <name>\n\n"

        ;;

    esac
}

# ── Auto-load Plugin yang Sudah Terpasang ────────────────────
_rex_load_plugins() {
    local plugin_dir="${REX_HOME:-$HOME/.rex}/plugins"
    [ -d "$plugin_dir" ] || return
    for f in "${plugin_dir}"/*.sh; do
        # shellcheck source=/dev/null
        [ -f "$f" ] && source "$f" 2>/dev/null
    done
}
_rex_load_plugins

# ============================================================
# SHELL PROMPT
# ============================================================
export PS1="\[${C_CYAN}\][Rex]\[${C_RESET}\] \[${C_WHITE}\]\W\[${C_RESET}\] \[${C_GREEN}\]▶\[${C_RESET}\] "

# ============================================================
# HOME SCREEN
# ============================================================

home() {
    clear

    printf "${C_CYAN}${C_BOLD}"
    printf '  ██████╗ ███████╗██╗  ██╗\n'
    printf '  ██╔══██╗██╔════╝╚██╗██╔╝\n'
    printf '  ██████╔╝█████╗   ╚███╔╝ \n'
    printf '  ██╔══██╗██╔══╝   ██╔██╗ \n'
    printf '  ██║  ██║███████╗██╔╝ ██╗\n'
    printf '  ╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝\n'

    printf "${C_WHITE}"
    printf '   ╔═╗╔╦╗╔═╗╦═╗╔╦╗╔═╗╔═╗\n'
    printf '   ╚═╗║║║╠═╣╠╦╝ ║ ║ ║╚═╗\n'
    printf '   ╚═╝╩ ╩╩ ╩╩╚═ ╩ ╚═╝╚═╝\n'

    printf "${C_RESET}\n"

    printf "  ${C_DIM}Welcome back to ${C_RESET}${C_CYAN}${C_BOLD}RexSmartOS${C_RESET}\n"
    printf "  ${C_DIM}Custom Termux Environment · v%s${C_RESET}\n\n" "${REX_VERSION:-1.0}"


    printf "  ${C_CYAN}${C_BOLD}╔════════════════════════════════════╗${C_RESET}\n"
    printf "  ${C_CYAN}${C_BOLD}║          RexSmartOS Home           ║${C_RESET}\n"
    printf "  ${C_CYAN}${C_BOLD}╚════════════════════════════════════╝${C_RESET}\n\n"


    printf "  ${C_GREEN}✔${C_RESET} System Ready\n"
    printf "  ${C_GREEN}✔${C_RESET} Shell Environment Loaded\n"
    printf "  ${C_GREEN}✔${C_RESET} Plugins Initialized\n\n"


    printf "  ${C_WHITE}Commands:${C_RESET}\n"
    printf "  ${C_GREEN}rexos-help${C_RESET}     Show available commands\n"
    printf "  ${C_GREEN}rexos-checkupdate${C_RESET}  Check system update\n"
    printf "  ${C_GREEN}plugin list${C_RESET}    Show installed plugins\n\n"


    printf "  ${C_DIM}────────────────────────────────────${C_RESET}\n"
    printf "  ${C_CYAN}RexSmartOS${C_RESET} is ready.\n\n"
}

# ============================================================
# END OF REXSMARTOS ENGINE
# ============================================================
