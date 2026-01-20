#!/bin/bash
# Module Scan : Détection de Backdoors (Netcat & Pipes)
# Basé sur la page 53 du support de cours

main_scan() {
    local deductions=0
    echo -e "\n\033[0;36m[BLUE TEAM] Recherche d'activités suspectes (Netcat/Pipes)\033[0m"

    # 1. Détection de processus Netcat actif (Page 53)
    # On utilise netstat car ss n'est peut-être pas sur Metasploitable 2
    if netstat -antp 2>/dev/null | grep -q "ESTABLISHED.*nc"; then
         echo -e "  \033[0;31m✗ ALERTE CRITIQUE : Reverse Shell Netcat détecté !\033[0m [-50pts]"
         echo -e "    Détail : $(netstat -antp 2>/dev/null | grep "nc")"
         deductions=$((deductions + 50))
    else
         echo -e "  \033[0;32m✓\033[0m Aucun shell Netcat actif détecté."
    fi

    # 2. Détection de Pipes suspects dans /tmp (Page 53)
    if find /tmp -name "f" -type p 2>/dev/null | grep -q .; then
         echo -e "  \033[0;31m✗ ALERTE : Pipe nommé suspect trouvé dans /tmp !\033[0m [-20pts]"
         deductions=$((deductions + 20))
    else
         echo -e "  \033[0;32m✓\033[0m Aucun pipe suspect trouvé."
    fi

    echo "$deductions"
}

export -f main_scan
