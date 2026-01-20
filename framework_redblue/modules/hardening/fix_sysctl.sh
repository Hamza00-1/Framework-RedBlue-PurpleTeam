#!/bin/bash
# Module Hardening Sysctl (Compatible Bash 3.2)

apply_sysctl() {
    local param="$1"
    local value="$2"
    
    # Application immédiate
    sysctl -w "$param=$value" > /dev/null 2>&1
    
    # Persistance (ajout dans le fichier conf)
    if grep -q "^$param" /etc/sysctl.conf; then
        sed -i "s/^$param.*/$param = $value/" /etc/sysctl.conf
    else
        echo "$param = $value" >> /etc/sysctl.conf
    fi
    echo -e "  \033[0;32m✓\033[0m Appliqué: $param = $value"
}

main_hardening() {
    echo -e "\n\033[0;36m[HARDENING SYSCTL] Application Correctifs Noyau\033[0m"
    
    # Liste des corrections
    apply_sysctl "net.ipv4.conf.all.accept_redirects" "0"
    apply_sysctl "net.ipv4.conf.all.accept_source_route" "0"
    apply_sysctl "net.ipv4.tcp_syncookies" "1"
    apply_sysctl "net.ipv4.icmp_echo_ignore_broadcasts" "1"
    
    # Rechargement
    sysctl -p > /dev/null 2>&1
    
    echo -e "\033[1;33mHardening Sysctl terminé\033[0m"
}

export -f main_hardening
