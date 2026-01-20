#!/bin/bash

################################################################################
# Module de Hardening PAM
# Applique les correctifs de sécurité pour la configuration PAM
################################################################################

# ============================================================================
# CONFIGURATION
# ============================================================================

PAM_COMMON_PASSWORD="/etc/pam.d/common-password"
PAM_COMMON_AUTH="/etc/pam.d/common-auth"
LIMITS_CONFIG="/etc/security/limits.conf"
LOGIN_DEFS="/etc/login.defs"

# ============================================================================
# FONCTIONS
# ============================================================================

# Configurer la complexité des mots de passe
configure_password_complexity() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}Configuration de la complexité des mots de passe...${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Configurerait la complexité des mots de passe"
        return 0
    fi
    
    # Vérifier si pwquality est installé
    if ! command -v pwmake &> /dev/null; then
        echo -e "  ${YELLOW}!${NC} libpwquality n'est pas installé, installation..."
        apt-get update > /dev/null 2>&1
        apt-get install -y libpwquality-tools > /dev/null 2>&1
    fi
    
    # Créer/mettre à jour la configuration pwquality
    cat > /etc/security/pwquality.conf << 'EOF'
# Configuration de complexité des mots de passe
minlen = 12
dcredit = -1
ucredit = -1
ocredit = -1
lcredit = -1
difok = 3
maxrepeat = 3
usercheck = 1
enforce_for_root
EOF
    
    echo -e "  ${GREEN}✓${NC} Configuration pwquality appliquée"
    
    return 0
}

# Configurer le verrouillage de compte
configure_account_lockout() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}Configuration du verrouillage de compte...${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Configurerait le verrouillage de compte"
        return 0
    fi
    
    # Créer les répertoires faillock s'ils n'existent pas
    mkdir -p /var/run/faillock
    chmod 755 /var/run/faillock
    
    # Créer la configuration faillock
    cat > /etc/security/faillock.conf << 'EOF'
# Configuration du verrouillage de compte
deny = 5
unlock_time = 900
fail_interval = 900
silent
EOF
    
    echo -e "  ${GREEN}✓${NC} Configuration faillock appliquée"
    
    return 0
}

# Configurer les limites de ressources
configure_resource_limits() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}Configuration des limites de ressources...${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Configurerait les limites de ressources"
        return 0
    fi
    
    # Ajouter les limites si elles n'existent pas
    if ! grep -q "^\*.*maxlogins" "${LIMITS_CONFIG}"; then
        echo "* soft maxlogins 10" >> "${LIMITS_CONFIG}"
        echo "* hard maxlogins 15" >> "${LIMITS_CONFIG}"
        echo -e "  ${GREEN}✓${NC} Limite de sessions simultanées configurée"
    fi
    
    if ! grep -q "^\*.*nofile" "${LIMITS_CONFIG}"; then
        echo "* soft nofile 1024" >> "${LIMITS_CONFIG}"
        echo "* hard nofile 65535" >> "${LIMITS_CONFIG}"
        echo -e "  ${GREEN}✓${NC} Limite de fichiers ouverts configurée"
    fi
    
    if ! grep -q "^\*.*nproc" "${LIMITS_CONFIG}"; then
        echo "* soft nproc 1024" >> "${LIMITS_CONFIG}"
        echo "* hard nproc 4096" >> "${LIMITS_CONFIG}"
        echo -e "  ${GREEN}✓${NC} Limite de processus configurée"
    fi
    
    return 0
}

# Configurer la politique de mots de passe (expiration)
configure_password_policy() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}Configuration de la politique de mots de passe...${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Configurerait la politique de mots de passe"
        return 0
    fi
    
    # Mettre à jour login.defs
    if [[ -f "${LOGIN_DEFS}" ]]; then
        # PASS_MAX_DAYS
        if grep -q "^PASS_MAX_DAYS" "${LOGIN_DEFS}"; then
            sed -i "s/^PASS_MAX_DAYS.*/PASS_MAX_DAYS   90/" "${LOGIN_DEFS}"
        else
            echo "PASS_MAX_DAYS   90" >> "${LOGIN_DEFS}"
        fi
        echo -e "  ${GREEN}✓${NC} Expiration des mots de passe: 90 jours"
        
        # PASS_MIN_DAYS
        if grep -q "^PASS_MIN_DAYS" "${LOGIN_DEFS}"; then
            sed -i "s/^PASS_MIN_DAYS.*/PASS_MIN_DAYS   1/" "${LOGIN_DEFS}"
        else
            echo "PASS_MIN_DAYS   1" >> "${LOGIN_DEFS}"
        fi
        echo -e "  ${GREEN}✓${NC} Délai minimum entre changements: 1 jour"
        
        # PASS_WARN_AGE
        if grep -q "^PASS_WARN_AGE" "${LOGIN_DEFS}"; then
            sed -i "s/^PASS_WARN_AGE.*/PASS_WARN_AGE   14/" "${LOGIN_DEFS}"
        else
            echo "PASS_WARN_AGE   14" >> "${LOGIN_DEFS}"
        fi
        echo -e "  ${GREEN}✓${NC} Avertissement avant expiration: 14 jours"
    fi
    
    return 0
}

# Configurer le timeout de session
configure_session_timeout() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}Configuration du timeout de session...${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Configurerait le timeout de session"
        return 0
    fi
    
    # Créer le profil de timeout
    cat > /etc/profile.d/timeout.sh << 'EOF'
# Timeout de session inactif
readonly TMOUT=900
export TMOUT
EOF
    
    chmod 644 /etc/profile.d/timeout.sh
    echo -e "  ${GREEN}✓${NC} Timeout de session configuré (15 minutes)"
    
    return 0
}

# ============================================================================
# MAIN HARDENING
# ============================================================================

main_hardening() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}[HARDENING PAM] Application des correctifs d'authentification${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "${YELLOW}Mode DRY-RUN: Aucune modification ne sera effectuée${NC}\n"
    fi
    
    # Appliquer chaque configuration
    configure_password_complexity "${dry_run}"
    configure_account_lockout "${dry_run}"
    configure_resource_limits "${dry_run}"
    configure_password_policy "${dry_run}"
    configure_session_timeout "${dry_run}"
    
    echo -e "\n${YELLOW}Hardening PAM terminé${NC}\n"
    
    return 0
}

# Exporter la fonction pour le framework
export -f main_hardening
