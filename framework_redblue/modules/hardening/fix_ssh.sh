#!/bin/bash
# Module Hardening SSH (Compatible Bash 3.2)

SSH_CONFIG="/etc/ssh/sshd_config"

# Fonction simple pour appliquer un paramètre
apply_param() {
    local param="$1"
    local value="$2"
    
    # Si le paramètre existe, on le modifie
    if grep -q "^$param" "$SSH_CONFIG"; then
        sed -i "s/^$param.*/$param $value/" "$SSH_CONFIG"
        echo -e "  \033[0;32m✓\033[0m Modifié: $param $value"
    else
        # Sinon on l'ajoute à la fin
        echo "$param $value" >> "$SSH_CONFIG"
        echo -e "  \033[0;32m✓\033[0m Ajouté: $param $value"
    fi
}

main_hardening() {
    echo -e "\n\033[0;36m[HARDENING SSH] Application Correctifs\033[0m"
    
    # 1. Backup
    cp "$SSH_CONFIG" "${SSH_CONFIG}.bak"
    
    # 2. Application des règles (LISTE SIMPLE)
    
    # On désactive le Root (C'est le plus important)
    apply_param "PermitRootLogin" "no"
    
    # ATTENTION : On garde "yes" ici pour que votre script Kali puisse se reconnecter !
    apply_param "PasswordAuthentication" "yes"
    
    apply_param "PermitEmptyPasswords" "no"
    apply_param "Protocol" "2"
    apply_param "X11Forwarding" "no"
    apply_param "MaxAuthTries" "3"
    
    # 3. Redémarrage du service
    echo -e "\nRedémarrage du service SSH..."
    /etc/init.d/ssh restart > /dev/null 2>&1
    
    echo -e "\033[1;33mHardening SSH terminé\033[0m"
}

export -f main_hardening
