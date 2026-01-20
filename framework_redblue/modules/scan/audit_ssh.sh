#!/bin/bash
# Module d'Audit SSH (Compatible Bash 3.2 / Metasploitable 2)

SSH_CONFIG="/etc/ssh/sshd_config"

# Fonction simple pour vérifier un paramètre
check_single_param() {
    local param="$1"
    local expected="$2"
    local penalty="$3"

    # On cherche la valeur dans le fichier
    # On utilise awk pour prendre le 2eme mot de la ligne qui commence par le paramètre
    local current=$(grep "^$param" "$SSH_CONFIG" | awk '{print $2}' | head -n 1)

    # Si vide, on considère que c'est une erreur ou par défaut
    if [ -z "$current" ]; then
        echo -e "  \033[0;31m✗\033[0m $param non trouvé (Attendu: $expected) [-${penalty}pts]"
        return $penalty
    fi

    # Comparaison (insensible à la casse avec tr)
    if [ "$(echo $current | tr '[:upper:]' '[:lower:]')" == "$(echo $expected | tr '[:upper:]' '[:lower:]')" ]; then
        echo -e "  \033[0;32m✓\033[0m $param = $current (OK)"
        return 0
    else
        echo -e "  \033[0;31m✗\033[0m $param = $current (Attendu: $expected) [-${penalty}pts]"
        return $penalty
    fi
}

main_scan() {
    local total_deductions=0

    echo -e "\n\033[0;36m[AUDIT SSH] Vérification Configuration SSH\033[0m"

    if [ ! -f "$SSH_CONFIG" ]; then
        echo "Fichier config non trouvé !"
        echo "100"
        return
    fi

    # --- LISTE DES VÉRIFICATIONS (Une par une pour compatibilité) ---

    # 1. Vérif Root Login
    check_single_param "PermitRootLogin" "no" "20"
    total_deductions=$((total_deductions + $?))

    # 2. Vérif Mot de passe
    check_single_param "PasswordAuthentication" "no" "15"
    total_deductions=$((total_deductions + $?))

    # 3. Vérif Mots de passe vides
    check_single_param "PermitEmptyPasswords" "no" "20"
    total_deductions=$((total_deductions + $?))

    # 4. Vérif Protocole
    check_single_param "Protocol" "2" "15"
    total_deductions=$((total_deductions + $?))

    echo -e "\n\033[1;33mDéductions SSH: ${total_deductions} points\033[0m"
    echo "$total_deductions"
}

export -f main_scan
