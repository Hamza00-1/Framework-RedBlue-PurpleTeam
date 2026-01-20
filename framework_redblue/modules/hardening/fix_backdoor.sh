#!/bin/bash
# Module Hardening : Protection contre Reverse Shell
# Basé sur la Page 55 du support de cours

main_hardening() {
    echo -e "\n\033[0;36m[HARDENING] Blocage des vecteurs d'attaque Reverse Shell\033[0m"

    # 1. Bloquer le port 4444 en sortie (Page 55)
    # Cela empêche la victime de "téléphoner" à l'attaquant
    echo -e "  \033[0;33m[FIREWALL]\033[0m Blocage du port 4444 (OUTPUT)..."
    
    # On vérifie si la règle existe déjà pour ne pas la mettre en double
    if ! iptables -C OUTPUT -p tcp --dport 4444 -j DROP 2>/dev/null; then
        iptables -A OUTPUT -p tcp --dport 4444 -j DROP
        echo -e "  \033[0;32m✓\033[0m Règle Firewall appliquée : DROP TCP 4444"
    else
        echo -e "  \033[0;32m✓\033[0m Règle Firewall déjà présente."
    fi

    # 2. Désactiver l'exécutable Netcat (Page 55)
    # "chmod 000 /bin/nc" -> Personne ne peut plus l'exécuter
    echo -e "  \033[0;33m[SYSTEM]\033[0m Désactivation du binaire Netcat..."
    
    if [ -f /bin/nc ]; then
        chmod 000 /bin/nc
        echo -e "  \033[0;32m✓\033[0m /bin/nc neutralisé (chmod 000)"
    elif [ -f /usr/bin/nc ]; then
        chmod 000 /usr/bin/nc
        echo -e "  \033[0;32m✓\033[0m /usr/bin/nc neutralisé (chmod 000)"
    else
        echo -e "  \033[0;33m!\033[0m Netcat non trouvé à l'emplacement standard."
    fi

    echo -e "\033[1;33mProtection Backdoor terminée\033[0m"
}

export -f main_hardening
