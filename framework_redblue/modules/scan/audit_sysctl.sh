#!/bin/bash
# Module d'Audit Sysctl (Compatible Bash 3.2)

check_sysctl() {
    local param="$1"
    local expected="$2"
    local penalty="$3"

    # Récupération de la valeur via la commande sysctl -n
    local current=$(sysctl -n "$param" 2>/dev/null)

    if [ "$current" == "$expected" ]; then
        echo -e "  \033[0;32m✓\033[0m $param = $current (OK)"
        return 0
    else
        echo -e "  \033[0;31m✗\033[0m $param = $current (Attendu: $expected) [-${penalty}pts]"
        return $penalty
    fi
}

main_scan() {
    local total_deductions=0
    echo -e "\n\033[0;36m[AUDIT SYSCTL] Vérification Noyau\033[0m"

    # --- LISTE DES VÉRIFICATIONS ---

    # 1. Redirections ICMP (Danger MITM)
    check_sysctl "net.ipv4.conf.all.accept_redirects" "0" "10"
    total_deductions=$((total_deductions + $?))

    # 2. Routage source (Danger Spoofing)
    check_sysctl "net.ipv4.conf.all.accept_source_route" "0" "10"
    total_deductions=$((total_deductions + $?))

    # 3. Syn Cookies (Protection DoS)
    check_sysctl "net.ipv4.tcp_syncookies" "1" "15"
    total_deductions=$((total_deductions + $?))

    echo -e "\n\033[1;33mDéductions Sysctl: ${total_deductions} points\033[0m"
    echo "$total_deductions"
}

export -f main_scan
