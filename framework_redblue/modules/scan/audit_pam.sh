#!/bin/bash
# Module d'Audit PAM (Version Compatible Metasploitable 2)

LOGIN_DEFS="/etc/login.defs"
LIMITS_CONFIG="/etc/security/limits.conf"

main_scan() {
    local total_deductions=0
    echo -e "\n\033[0;36m[AUDIT PAM] Vérification Politique Authentification\033[0m"

    # 1. Vérification Expiration Mots de Passe (Réparable via login.defs)
    # On cherche la valeur de PASS_MAX_DAYS
    local max_days=$(grep "^PASS_MAX_DAYS" $LOGIN_DEFS | awk '{print $2}')
    
    if [ "$max_days" -le "90" ]; then
        echo -e "  \033[0;32m✓\033[0m Expiration mots de passe configurée ($max_days jours)"
    else
        echo -e "  \033[0;31m✗\033[0m Expiration trop longue ($max_days jours) [-10pts]"
        total_deductions=$((total_deductions + 10))
    fi

    # 2. Vérification Limites Sessions (Réparable via limits.conf)
    if grep -q "maxlogins" $LIMITS_CONFIG; then
         echo -e "  \033[0;32m✓\033[0m Protection Anti-DoS (maxlogins) active"
    else
         echo -e "  \033[0;31m✗\033[0m Aucune limite de session (Risque DoS) [-10pts]"
         total_deductions=$((total_deductions + 10))
    fi

    echo -e "\n\033[1;33mDéductions PAM: ${total_deductions} points\033[0m"
    echo "$total_deductions"
}

export -f main_scan
