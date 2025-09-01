#!/bin/bash
# ==========================================================
#  BashGuard v1.0 - Professional Linux & Website Security Scanner
#  Author: Jatin Garg
#  GitHub/LinkedIn: www.linkedin.com/in/jatin-garg-0795ab317
# ==========================================================

# --- Banner ---
banner() {
    clear
    echo "=========================================================="
    echo "   ██████╗   █████╗  ███████╗ ██╗  ██╗  ██████╗  ██╗   ██╗ "
    echo "   ██╔══██╗ ██╔══██╗ ██╔════╝ ██║  ██║ ██╔═══██╗ ██║   ██║ "
    echo "   ██████╔╝ ███████║ ███████╗ ███████║ ██║   ██║ ██║   ██║ "
    echo "   ██╔═══╝  ██╔══██║ ╚════██║ ██╔══██║ ██║   ██║ ██║   ██║ "
    echo "   ██║      ██║  ██║ ███████║ ██║  ██║ ╚██████╔╝ ╚██████╔╝ "
    echo "   ╚═╝      ╚═╝  ╚═╝ ╚══════╝ ╚═╝  ╚═╝  ╚═════╝   ╚═════╝  "
    echo "=========================================================="
    echo "             BashGuard v1.0 - Security Scanner             "
    echo "=========================================================="
    echo
    echo "[!] Disclaimer: This tool is for ETHICAL use only."
    echo "    Use responsibly. The author is not responsible for"
    echo "    any misuse or damage caused by this tool."
    echo
}

# --- Functions ---
suspicious_processes() {
    echo "[*] Checking suspicious processes..."
    ps aux | grep -E "nc|netcat|ncat|python|perl|ruby" | grep -v grep
}

suspicious_files() {
    echo "[*] Searching for suspicious files..."
    find / -type f \( -name "*.sh" -o -name "*.py" -o -name "*.pl" \) \
        ! -path "$HOME/venv/*" \
        ! -path "/usr/lib/python3.*/*" \
        ! -path "/usr/share/*" \
        ! -path "/var/lib/*" \
        ! -path "/proc/*" \
        ! -path "/sys/*" \
        ! -path "/dev/*" \
        2>/dev/null | head -n 20
}

recently_modified() {
    echo "[*] Recently modified files..."
    find /etc /var /usr -type f -mtime -2 2>/dev/null | head -n 20
}

hidden_executables() {
    echo "[*] Searching for hidden executables..."
    find / -type f -name ".*" -executable \
        ! -path "$HOME/venv/*" \
        ! -path "/usr/lib/python3.*/*" \
        ! -path "/usr/share/*" \
        ! -path "/var/lib/*" \
        ! -path "/proc/*" \
        ! -path "/sys/*" \
        ! -path "/dev/*" \
        2>/dev/null | head -n 20
}

network_activity() {
    echo "[*] Active network connections..."
    ss -tulnp
}

autostart_jobs() {
    echo "[*] Checking autostart services and cron jobs..."
    systemctl list-unit-files --type=service | grep enabled
    crontab -l 2>/dev/null
}

hash_scan() {
    HASH_DB="$HOME/bashguard_hashes.txt"
    if [ ! -f "$HASH_DB" ]; then
        echo "[!] Hash database not found at $HASH_DB"
        return
    fi
    echo "[*] Performing hash-based scan..."
    while read -r file expected_hash; do
        if [ -f "$file" ]; then
            current_hash=$(sha256sum "$file" | awk '{print $1}')
            if [ "$current_hash" != "$expected_hash" ]; then
                echo "[!] ALERT: Hash mismatch detected in $file"
            fi
        fi
    done < "$HASH_DB"
}

website_scan() {
    read -p "Enter website URL (e.g., https://example.com): " url
    echo "[*] Scanning website: $url"
    status=$(curl -o /dev/null -s -w "%{http_code}" "$url")
    server=$(curl -sI "$url" | grep -i "Server:")
    powered=$(curl -sI "$url" | grep -i "X-Powered-By:")
    echo "HTTP Status: $status"
    [ -n "$server" ] && echo "$server"
    [ -n "$powered" ] && echo "$powered"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - Website scan completed for $url"
}

full_scan() {
    suspicious_processes
    suspicious_files
    recently_modified
    hidden_executables
    network_activity
    autostart_jobs
    hash_scan
    website_scan
}

# --- Main Menu Loop ---
while true; do
    banner
    echo "Select a scan option:"
    echo "1) Suspicious processes"
    echo "2) Suspicious files"
    echo "3) Recently modified files"
    echo "4) Hidden executables"
    echo "5) Network activity"
    echo "6) Autostart & cron jobs"
    echo "7) Hash-based malware scan"
    echo "8) Website scan"
    echo "9) Full system scan"
    echo "0) Exit"
    echo

    read -p "Enter choice [0-9]: " choice
    echo

    case $choice in
        1) suspicious_processes ;;
        2) suspicious_files ;;
        3) recently_modified ;;
        4) hidden_executables ;;
        5) network_activity ;;
        6) autostart_jobs ;;
        7) hash_scan ;;
        8) website_scan ;;
        9) full_scan ;;
        0) echo "Exiting BashGuard. Stay safe!"; exit 0 ;;
        *) echo "Invalid choice. Try again." ;;
    esac

    echo
    echo "=========================================================="
    echo " ✅ Scan Completed"
    echo "=========================================================="
    echo
    read -p "Press Enter to return to menu..."
done
