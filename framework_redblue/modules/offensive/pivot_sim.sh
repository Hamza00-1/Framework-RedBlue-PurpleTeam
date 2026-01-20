#!/bin/bash

################################################################################
# Module d'Offensive - Simulation de Pivot Local
# Simule une élévation de privilèges et un mouvement latéral local
################################################################################

# ============================================================================
# CONFIGURATION
# ============================================================================

REPORT_FILE="/tmp/pivot_report.txt"

# ============================================================================
# FONCTIONS
# ============================================================================

# Analyser les permissions des fichiers sensibles
analyze_sensitive_files() {
    echo -e "\n${CYAN}[PIVOT] Analyse des fichiers sensibles...${NC}\n"
    
    local sensitive_files=(
        "/etc/passwd"
        "/etc/shadow"
        "/etc/sudoers"
        "/root/.ssh/id_rsa"
        "/root/.bash_history"
        "/home/*/.ssh/id_rsa"
        "/home/*/.bash_history"
        "/var/log/auth.log"
        "/var/log/syslog"
    )
    
    echo "=== Analyse des Permissions Sensibles ===" > "${REPORT_FILE}"
    echo "Date: $(date)" >> "${REPORT_FILE}"
    echo "" >> "${REPORT_FILE}"
    
    for file_pattern in "${sensitive_files[@]}"; do
        # Utiliser find pour gérer les patterns
        while IFS= read -r file; do
            if [[ -e "${file}" ]]; then
                local perms=$(ls -ld "${file}" 2>/dev/null | awk '{print $1}')
                local owner=$(ls -ld "${file}" 2>/dev/null | awk '{print $3":"$4}')
                
                echo "Fichier: ${file}" >> "${REPORT_FILE}"
                echo "  Permissions: ${perms}" >> "${REPORT_FILE}"
                echo "  Propriétaire: ${owner}" >> "${REPORT_FILE}"
                
                # Vérifier si le fichier est lisible par les utilisateurs normaux
                if [[ -r "${file}" ]] && [[ ! -O "${file}" ]]; then
                    echo -e "  ${RED}⚠ Lisible par utilisateur normal!${NC}" | tee -a "${REPORT_FILE}"
                fi
                echo "" >> "${REPORT_FILE}"
            fi
        done < <(find $(dirname "${file_pattern}") -name "$(basename "${file_pattern}")" 2>/dev/null)
    done
    
    cat "${REPORT_FILE}"
}

# Chercher les clés SSH mal protégées
find_ssh_keys() {
    echo -e "\n${CYAN}[PIVOT] Recherche de clés SSH mal protégées...${NC}\n"
    
    echo "" >> "${REPORT_FILE}"
    echo "=== Recherche de Clés SSH ===" >> "${REPORT_FILE}"
    
    local key_count=0
    
    while IFS= read -r key_file; do
        if [[ -f "${key_file}" ]]; then
            local perms=$(ls -l "${key_file}" | awk '{print $1}')
            echo "Clé trouvée: ${key_file}" >> "${REPORT_FILE}"
            echo "  Permissions: ${perms}" >> "${REPORT_FILE}"
            
            # Vérifier les permissions (doivent être 600)
            if [[ "${perms}" != "-rw-------" ]]; then
                echo -e "  ${RED}⚠ Permissions non optimales (600 recommandé)${NC}" | tee -a "${REPORT_FILE}"
            fi
            
            key_count=$(( key_count + 1 ))
        fi
    done < <(find /home /root -name "id_rsa" -o -name "id_dsa" -o -name "id_ecdsa" 2>/dev/null)
    
    echo -e "\n${YELLOW}Clés SSH trouvées: ${key_count}${NC}"
    echo "Clés SSH trouvées: ${key_count}" >> "${REPORT_FILE}"
}

# Analyser les fichiers SUID/SGID
analyze_suid_sgid() {
    echo -e "\n${CYAN}[PIVOT] Analyse des binaires SUID/SGID...${NC}\n"
    
    echo "" >> "${REPORT_FILE}"
    echo "=== Binaires SUID/SGID ===" >> "${REPORT_FILE}"
    
    local suid_count=0
    
    while IFS= read -r file; do
        if [[ -f "${file}" ]]; then
            local perms=$(ls -l "${file}" | awk '{print $1}')
            echo "Binaire: ${file}" >> "${REPORT_FILE}"
            echo "  Permissions: ${perms}" >> "${REPORT_FILE}"
            
            suid_count=$(( suid_count + 1 ))
            
            # Limiter l'affichage à 10 fichiers
            if [[ ${suid_count} -le 10 ]]; then
                echo -e "  ${YELLOW}${perms}${NC} ${file}"
            fi
        fi
    done < <(find / -perm /4000 -o -perm /2000 2>/dev/null | head -20)
    
    echo -e "\n${YELLOW}Binaires SUID/SGID trouvés: ${suid_count} (limité à 20)${NC}"
    echo "Binaires SUID/SGID trouvés: ${suid_count}" >> "${REPORT_FILE}"
}

# Analyser les services vulnérables
analyze_vulnerable_services() {
    echo -e "\n${CYAN}[PIVOT] Analyse des services potentiellement vulnérables...${NC}\n"
    
    echo "" >> "${REPORT_FILE}"
    echo "=== Services Exécutés ===" >> "${REPORT_FILE}"
    
    # Lister les services actifs
    echo "Services actifs:" >> "${REPORT_FILE}"
    systemctl list-units --type=service --state=running --no-pager 2>/dev/null | grep -v "UNIT\|loaded" >> "${REPORT_FILE}" || ps aux >> "${REPORT_FILE}"
    
    # Vérifier les versions des services critiques
    echo "" >> "${REPORT_FILE}"
    echo "=== Versions des Services ===" >> "${REPORT_FILE}"
    
    # SSH
    if command -v sshd &> /dev/null; then
        echo "SSH: $(sshd -V 2>&1 | head -1)" >> "${REPORT_FILE}"
    fi
    
    # Apache
    if command -v apache2 &> /dev/null; then
        echo "Apache: $(apache2 -v 2>&1 | grep "Server version" | head -1)" >> "${REPORT_FILE}"
    fi
    
    # Nginx
    if command -v nginx &> /dev/null; then
        echo "Nginx: $(nginx -v 2>&1)" >> "${REPORT_FILE}"
    fi
}

# Simuler une tentative de pivot
simulate_pivot_attempt() {
    echo -e "\n${CYAN}[PIVOT] Simulation de tentative de pivot local...${NC}\n"
    
    echo "" >> "${REPORT_FILE}"
    echo "=== Simulation de Pivot Local ===" >> "${REPORT_FILE}"
    echo "Tentative 1: Vérification des droits sudo" >> "${REPORT_FILE}"
    
    # Vérifier les droits sudo (sans exécuter de commandes)
    if sudo -l > /dev/null 2>&1; then
        echo "  ✓ Utilisateur peut exécuter des commandes sudo" >> "${REPORT_FILE}"
        sudo -l >> "${REPORT_FILE}" 2>&1 || echo "  (Détails masqués)" >> "${REPORT_FILE}"
    else
        echo "  ✗ Pas de droits sudo détectés" >> "${REPORT_FILE}"
    fi
    
    echo "" >> "${REPORT_FILE}"
    echo "Tentative 2: Vérification des fichiers de configuration mal protégés" >> "${REPORT_FILE}"
    
    # Chercher les fichiers de configuration lisibles
    local config_files=$(find /etc -type f -readable 2>/dev/null | wc -l)
    echo "  Fichiers de configuration lisibles: ${config_files}" >> "${REPORT_FILE}"
    
    echo "" >> "${REPORT_FILE}"
    echo "Tentative 3: Recherche de secrets dans les variables d'environnement" >> "${REPORT_FILE}"
    env | grep -i "password\|secret\|token\|key" >> "${REPORT_FILE}" 2>/dev/null || echo "  Aucun secret détecté" >> "${REPORT_FILE}"
    
    echo -e "${YELLOW}Simulation de pivot terminée${NC}"
}

# ============================================================================
# MAIN OFFENSIVE
# ============================================================================

main_offensive() {
    echo -e "\n${CYAN}[OFFENSIVE] Simulation de Pivot Local${NC}\n"
    
    echo -e "${YELLOW}Cette simulation teste les vecteurs d'attaque locaux.${NC}"
    echo -e "${YELLOW}Aucune action malveillante ne sera effectuée.${NC}\n"
    
    # Exécuter les analyses
    analyze_sensitive_files
    find_ssh_keys
    analyze_suid_sgid
    analyze_vulnerable_services
    simulate_pivot_attempt
    
    # Afficher le rapport
    echo -e "\n${GREEN}✓${NC} Rapport de pivot sauvegardé: ${REPORT_FILE}"
    
    return 0
}

# Exporter la fonction pour le framework
export -f main_offensive
