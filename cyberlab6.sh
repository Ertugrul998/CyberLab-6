#!/usr/bin/env bash

# ============================================================
# CYBERLAB-6 PROFESSIONAL EDITION
# Network Security & Diagnostics Toolkit
#
# Yalnızca kendi sistemlerinde ve izinli ağlarda kullan.
# ============================================================

set -u

# ─────────────────────────────────────────────────────────────
# COLORS
# ─────────────────────────────────────────────────────────────

RED="\033[1;31m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
MAGENTA="\033[1;35m"
CYAN="\033[1;36m"
WHITE="\033[1;37m"
GRAY="\033[0;90m"
RESET="\033[0m"

# ─────────────────────────────────────────────────────────────
# PATHS
# ─────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
REPORT_DIR="$PROJECT_DIR/reports"
LOG_FILE="$REPORT_DIR/cyberlab6.log"

mkdir -p "$REPORT_DIR"

# ─────────────────────────────────────────────────────────────
# GENERAL FUNCTIONS
# ─────────────────────────────────────────────────────────────

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

timestamp() {
    date +"%Y-%m-%d_%H-%M-%S"
}

log_event() {
    printf "[%s] %s\n" "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$LOG_FILE"
}

pause_menu() {
    echo
    read -rp "Menüye dönmek için ENTER'a bas..."
}

print_line() {
    printf '═%.0s' {1..68}
    echo
}

section_header() {
    clear

    echo -e "${CYAN}"
    echo "╔══════════════════════════════════════════════════════════════════╗"
    printf "║  ${WHITE}%-64s${CYAN}║\n" "$1"
    echo "╚══════════════════════════════════════════════════════════════════╝"
    echo -e "${RESET}"
}

get_primary_ip() {
    local ip_address

    ip_address="$(hostname -I 2>/dev/null | awk '{print $1}')"
    printf "%s" "${ip_address:-N/A}"
}

get_default_gateway() {
    ip route 2>/dev/null | awk '/default/ {print $3; exit}'
}

show_status() {
    local gateway
    local network_status

    gateway="$(get_default_gateway)"

    if [[ -n "$gateway" ]]; then
        network_status="${GREEN}ONLINE${RESET}"
    else
        network_status="${RED}OFFLINE${RESET}"
    fi

    echo -e "${GRAY}SYSTEM STATUS${RESET}"
    echo -e "  User       : ${WHITE}$(whoami)${RESET}"
    echo -e "  Host       : ${WHITE}$(hostname)${RESET}"
    echo -e "  Local IP   : ${WHITE}$(get_primary_ip)${RESET}"
    echo -e "  Gateway    : ${WHITE}${gateway:-N/A}${RESET}"
    echo -e "  Network    : ${network_status}"
    echo -e "  Kernel     : ${WHITE}$(uname -r)${RESET}"
    echo -e "  Time       : ${WHITE}$(date '+%d.%m.%Y %H:%M:%S')${RESET}"
}

show_banner() {
    clear

    echo -e "${RED}"
    cat <<'EOF'
 ██████╗██╗   ██╗██████╗ ███████╗██████╗ ██╗      █████╗ ██████╗
██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗██║     ██╔══██╗██╔══██╗
██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝██║     ███████║██████╔╝
██║       ╚██╔╝  ██╔══██╗██╔══╝  ██╔══██╗██║     ██╔══██║██╔══██╗
╚██████╗   ██║   ██████╔╝███████╗██║  ██║███████╗██║  ██║██████╔╝
 ╚═════╝   ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝╚═════╝
EOF
    echo -e "${RESET}"

    echo -e "${CYAN}╔══════════════════════════════════════════════════════════════════╗"
    echo -e "║ ${WHITE}CYBERLAB-6 PRO v6.0 — ADVANCED SECURITY OPERATIONS${CYAN}            ║"
    echo -e "╚══════════════════════════════════════════════════════════════════╝${RESET}"

    echo
    show_status
    echo

    echo -e "${CYAN}╔════════════════════════ NETWORK MODULES ═════════════════════════╗${RESET}"
    echo -e "${WHITE} [41]${RESET} Open Ports Inspector"
    echo -e "${WHITE} [42]${RESET} Listening Services Inspector"
    echo -e "${WHITE} [43]${RESET} Active Connections Monitor"
    echo -e "${WHITE} [44]${RESET} Routing Table Analyzer"
    echo -e "${WHITE} [45]${RESET} DNS Configuration Inspector"
    echo -e "${WHITE} [46]${RESET} Network Interfaces Inspector"
    echo -e "${WHITE} [47]${RESET} Firewall Inspector"
    echo -e "${WHITE} [48]${RESET} Ping & Latency Test"
    echo -e "${WHITE} [49]${RESET} Internet Connectivity Diagnostics"
    echo -e "${WHITE} [50]${RESET} Host Intelligence Report"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════════════════╝${RESET}"

    echo
    echo -e "${RED} [0]${RESET} Exit"
    echo
}

# ─────────────────────────────────────────────────────────────
# MODULE 41 — OPEN PORTS
# ─────────────────────────────────────────────────────────────

open_ports_inspector() {
    section_header "MODULE 41 — OPEN PORTS INSPECTOR"

    echo -e "${YELLOW}[i] Yerel sistemde dinlenen TCP ve UDP portları:${RESET}"
    echo

    if command_exists ss; then
        ss -tuln
    elif command_exists netstat; then
        netstat -tuln
    else
        echo -e "${RED}[ERROR] ss ve netstat bulunamadı.${RESET}"
    fi

    log_event "Module 41 executed: Open ports inspected"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 42 — LISTENING SERVICES
# ─────────────────────────────────────────────────────────────

listening_services_inspector() {
    section_header "MODULE 42 — LISTENING SERVICES INSPECTOR"

    echo -e "${YELLOW}[i] Port dinleyen uygulamalar ve süreçler:${RESET}"
    echo

    if command_exists ss; then
        sudo ss -tulpn
    elif command_exists lsof; then
        sudo lsof -nP -iTCP -sTCP:LISTEN
    else
        echo -e "${RED}[ERROR] Gerekli araç bulunamadı.${RESET}"
    fi

    log_event "Module 42 executed: Listening services inspected"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 43 — ACTIVE CONNECTIONS
# ─────────────────────────────────────────────────────────────

active_connections_monitor() {
    section_header "MODULE 43 — ACTIVE CONNECTIONS MONITOR"

    echo -e "${YELLOW}[i] Aktif TCP bağlantıları:${RESET}"
    echo

    if command_exists ss; then
        ss -tanp 2>/dev/null | awk '
            NR == 1 ||
            /ESTAB/ ||
            /SYN-SENT/ ||
            /SYN-RECV/ ||
            /FIN-WAIT/ ||
            /TIME-WAIT/
        '
    elif command_exists netstat; then
        netstat -tanp 2>/dev/null
    else
        echo -e "${RED}[ERROR] ss veya netstat bulunamadı.${RESET}"
    fi

    log_event "Module 43 executed: Active connections monitored"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 44 — ROUTING TABLE
# ─────────────────────────────────────────────────────────────

routing_table_analyzer() {
    section_header "MODULE 44 — ROUTING TABLE ANALYZER"

    echo -e "${YELLOW}[DEFAULT GATEWAY]${RESET}"
    ip route show default 2>/dev/null || true

    echo
    echo -e "${YELLOW}[FULL ROUTING TABLE]${RESET}"
    ip route 2>/dev/null || route -n

    echo
    echo -e "${YELLOW}[ROUTE TEST: 1.1.1.1]${RESET}"
    ip route get 1.1.1.1 2>/dev/null || true

    log_event "Module 44 executed: Routing table analyzed"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 45 — DNS
# ─────────────────────────────────────────────────────────────

dns_configuration_inspector() {
    section_header "MODULE 45 — DNS CONFIGURATION INSPECTOR"

    echo -e "${YELLOW}[/etc/resolv.conf]${RESET}"
    echo

    if [[ -r /etc/resolv.conf ]]; then
        cat /etc/resolv.conf
    else
        echo -e "${RED}[ERROR] /etc/resolv.conf okunamadı.${RESET}"
    fi

    echo
    echo -e "${YELLOW}[DNS RESOLUTION TEST]${RESET}"

    if getent hosts github.com >/dev/null 2>&1; then
        echo -e "${GREEN}[OK] github.com çözümlendi:${RESET}"
        getent hosts github.com | head -n 2
    else
        echo -e "${RED}[FAIL] DNS çözümleme başarısız.${RESET}"
    fi

    if command_exists resolvectl; then
        echo
        echo -e "${YELLOW}[RESOLVECTL STATUS]${RESET}"
        resolvectl status 2>/dev/null | less
    fi

    log_event "Module 45 executed: DNS configuration inspected"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 46 — INTERFACES
# ─────────────────────────────────────────────────────────────

network_interfaces_inspector() {
    section_header "MODULE 46 — NETWORK INTERFACES INSPECTOR"

    echo -e "${YELLOW}[INTERFACE SUMMARY]${RESET}"
    ip -brief address

    echo
    echo -e "${YELLOW}[INTERFACE STATES]${RESET}"
    ip -brief link

    echo
    echo -e "${YELLOW}[MAC ADDRESSES]${RESET}"
    ip link show | grep -E '^[0-9]+:|link/ether' || true

    log_event "Module 46 executed: Network interfaces inspected"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 47 — FIREWALL
# ─────────────────────────────────────────────────────────────

firewall_inspector() {
    section_header "MODULE 47 — FIREWALL INSPECTOR"

    local detected=0

    if command_exists ufw; then
        detected=1
        echo -e "${YELLOW}[UFW STATUS]${RESET}"
        sudo ufw status verbose
        echo
    fi

    if command_exists firewall-cmd; then
        detected=1
        echo -e "${YELLOW}[FIREWALLD STATUS]${RESET}"
        sudo firewall-cmd --state 2>/dev/null || true
        sudo firewall-cmd --list-all 2>/dev/null || true
        echo
    fi

    if command_exists nft; then
        detected=1
        echo -e "${YELLOW}[NFTABLES RULESET]${RESET}"
        sudo nft list ruleset 2>/dev/null | less
    elif command_exists iptables; then
        detected=1
        echo -e "${YELLOW}[IPTABLES RULES]${RESET}"
        sudo iptables -L -n -v
    fi

    if [[ "$detected" -eq 0 ]]; then
        echo -e "${RED}[WARN] Desteklenen firewall aracı bulunamadı.${RESET}"
    fi

    log_event "Module 47 executed: Firewall inspected"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 48 — PING
# ─────────────────────────────────────────────────────────────

ping_latency_test() {
    section_header "MODULE 48 — PING & LATENCY TEST"

    echo -e "${YELLOW}Yalnızca sana ait veya izinli hedefleri test et.${RESET}"
    echo

    read -rp "Hedef IP veya alan adı: " target

    if [[ -z "$target" ]]; then
        echo -e "${RED}[ERROR] Hedef boş bırakılamaz.${RESET}"
        pause_menu
        return
    fi

    if [[ ! "$target" =~ ^[A-Za-z0-9._:-]+$ ]]; then
        echo -e "${RED}[ERROR] Geçersiz hedef biçimi.${RESET}"
        pause_menu
        return
    fi

    echo
    echo -e "${CYAN}[>] $target hedefine 4 paket gönderiliyor...${RESET}"
    echo

    ping -c 4 -W 3 -- "$target"

    log_event "Module 48 executed: Ping test for $target"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 49 — CONNECTIVITY
# ─────────────────────────────────────────────────────────────

internet_connectivity_diagnostics() {
    section_header "MODULE 49 — INTERNET CONNECTIVITY DIAGNOSTICS"

    local gateway
    gateway="$(get_default_gateway)"

    echo -e "${YELLOW}[1/4] DEFAULT GATEWAY${RESET}"

    if [[ -n "$gateway" ]]; then
        if ping -c 2 -W 2 -- "$gateway" >/dev/null 2>&1; then
            echo -e "${GREEN}[OK] Gateway erişilebilir: $gateway${RESET}"
        else
            echo -e "${RED}[FAIL] Gateway yanıt vermiyor: $gateway${RESET}"
        fi
    else
        echo -e "${RED}[FAIL] Gateway bulunamadı.${RESET}"
    fi

    echo
    echo -e "${YELLOW}[2/4] EXTERNAL IP${RESET}"

    if ping -c 2 -W 2 -- 1.1.1.1 >/dev/null 2>&1; then
        echo -e "${GREEN}[OK] Dış IP erişimi çalışıyor.${RESET}"
    else
        echo -e "${RED}[FAIL] Dış IP erişimi başarısız.${RESET}"
    fi

    echo
    echo -e "${YELLOW}[3/4] DNS RESOLUTION${RESET}"

    if getent hosts github.com >/dev/null 2>&1; then
        echo -e "${GREEN}[OK] DNS çözümleme çalışıyor.${RESET}"
        getent hosts github.com | head -n 1
    else
        echo -e "${RED}[FAIL] DNS çözümleme başarısız.${RESET}"
    fi

    echo
    echo -e "${YELLOW}[4/4] HTTPS CONNECTION${RESET}"

    if command_exists curl; then
        if curl -4 -sS -I --max-time 8 \
            https://example.com >/dev/null 2>&1; then
            echo -e "${GREEN}[OK] HTTPS bağlantısı çalışıyor.${RESET}"
        else
            echo -e "${RED}[FAIL] HTTPS bağlantısı kurulamadı.${RESET}"
        fi
    else
        echo -e "${YELLOW}[WARN] curl bulunamadı; test atlandı.${RESET}"
    fi

    log_event "Module 49 executed: Connectivity diagnostics completed"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# MODULE 50 — REPORT
# ─────────────────────────────────────────────────────────────

host_intelligence_report() {
    section_header "MODULE 50 — HOST INTELLIGENCE REPORT"

    local report_file
    report_file="$REPORT_DIR/host_report_$(timestamp).txt"

    {
        echo "CYBERLAB-5 PROFESSIONAL HOST REPORT"
        echo "Generated: $(date)"
        print_line
        echo

        echo "[IDENTITY]"
        whoami
        id
        echo

        echo "[HOST]"
        hostname
        hostnamectl 2>/dev/null || true
        echo

        echo "[OPERATING SYSTEM]"
        cat /etc/os-release 2>/dev/null || true
        echo

        echo "[KERNEL]"
        uname -a
        echo

        echo "[UPTIME]"
        uptime
        echo

        echo "[NETWORK INTERFACES]"
        ip -brief address
        echo

        echo "[ROUTING TABLE]"
        ip route
        echo

        echo "[DNS]"
        cat /etc/resolv.conf 2>/dev/null || true
        echo

        echo "[LISTENING PORTS]"
        ss -tuln 2>/dev/null || true
        echo

        echo "[MEMORY]"
        free -h
        echo

        echo "[DISK]"
        df -h
        echo

    } | tee "$report_file"

    echo
    echo -e "${GREEN}[SUCCESS] Rapor oluşturuldu:${RESET}"
    echo -e "${WHITE}$report_file${RESET}"

    log_event "Module 50 executed: Report saved to $report_file"
    pause_menu
}

# ─────────────────────────────────────────────────────────────
# EXIT SCREEN
# ─────────────────────────────────────────────────────────────

exit_screen() {
    clear

    echo -e "${RED}"
    cat <<'EOF'
╔══════════════════════════════════════════════════════════════════╗
║                    CYBERLAB-6 SESSION CLOSED                     ║
║                     Stay curious. Stay secure.                   ║
╚══════════════════════════════════════════════════════════════════╝
EOF
    echo -e "${RESET}"

    log_event "CyberLab-6 closed"
    exit 0
}

# ─────────────────────────────────────────────────────────────
# MAIN LOOP
# ─────────────────────────────────────────────────────────────

log_event "CyberLab-6 started"

while true; do
    show_banner
    read -rp "CyberLab-6@$(hostname) > " selection

    case "$selection" in
        41) open_ports_inspector ;;
        42) listening_services_inspector ;;
        43) active_connections_monitor ;;
        44) routing_table_analyzer ;;
        45) dns_configuration_inspector ;;
        46) network_interfaces_inspector ;;
        47) firewall_inspector ;;
        48) ping_latency_test ;;
        49) internet_connectivity_diagnostics ;;
        50) host_intelligence_report ;;
        0)  exit_screen ;;
        *)
            echo -e "${RED}[ERROR] 0 veya 41-50 arasında seçim yap.${RESET}"
            sleep 1
            ;;
    esac
done
