#!/bin/bash

################################################################################
# Script d'Installation du Framework
# Configure l'environnement et les dépendances
################################################################################

set -euo pipefail

# ============================================================================
# CONFIGURATION
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRAMEWORK_DIR="${SCRIPT_DIR}"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# ============================================================================
# FONCTIONS
# ============================================================================

print_header() {
    echo -e "\n${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Installation du Framework d'Audit et Hardening (Projet 5) ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}\n"
}

print_section() {
    echo -e "\n${BLUE}→ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}!${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Vérifier les privilèges root
check_root() {
    print_section "Vérification des privilèges"
    
    if [[ $EUID -ne 0 ]]; then
        print_error "Ce script doit être exécuté en tant que root."
        echo "Utilisez: sudo $0"
        exit 1
    fi
    
    print_success "Privilèges root détectés"
}

# Vérifier les dépendances
check_dependencies() {
    print_section "Vérification des dépendances"
    
    local missing_deps=()
    local required_commands=(
        "bash"
        "sed"
        "awk"
        "grep"
        "find"
        "systemctl"
        "sysctl"
        "ip"
    )
    
    for cmd in "${required_commands[@]}"; do
        if ! command -v "${cmd}" &> /dev/null; then
            missing_deps+=("${cmd}")
        else
            print_success "${cmd} trouvé"
        fi
    done
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        print_warning "Commandes manquantes: ${missing_deps[*]}"
        print_warning "Certaines fonctionnalités peuvent ne pas fonctionner"
    fi
}

# Créer les répertoires
create_directories() {
    print_section "Création des répertoires"
    
    local dirs=(
        "logs"
        "reports"
        "backups"
        "config"
    )
    
    for dir in "${dirs[@]}"; do
        if mkdir -p "${FRAMEWORK_DIR}/${dir}"; then
            print_success "Répertoire créé: ${dir}"
        else
            print_error "Impossible de créer: ${dir}"
            return 1
        fi
    done
}

# Configurer les permissions
setup_permissions() {
    print_section "Configuration des permissions"
    
    # Rendre les scripts exécutables
    chmod +x "${FRAMEWORK_DIR}/framework.sh" 2>/dev/null || print_warning "Impossible de modifier framework.sh"
    chmod +x "${FRAMEWORK_DIR}/modules/scan/"*.sh 2>/dev/null || print_warning "Impossible de modifier les modules de scan"
    chmod +x "${FRAMEWORK_DIR}/modules/hardening/"*.sh 2>/dev/null || print_warning "Impossible de modifier les modules de hardening"
    chmod +x "${FRAMEWORK_DIR}/modules/offensive/"*.sh 2>/dev/null || print_warning "Impossible de modifier les modules d'offensive"
    
    print_success "Permissions configurées"
}

# Installer les paquets optionnels
install_optional_packages() {
    print_section "Installation des paquets optionnels"
    
    local optional_packages=(
        "libpwquality-tools:Outils de complexité de mot de passe"
        "arp-scan:Scanner ARP avancé"
        "net-tools:Outils réseau (netstat, ifconfig)"
        "curl:Utilitaire de transfert de données"
    )
    
    for package_info in "${optional_packages[@]}"; do
        IFS=':' read -r package description <<< "${package_info}"
        
        if command -v apt-get &> /dev/null; then
            if apt-cache search "^${package}$" > /dev/null 2>&1; then
                print_warning "Installation de ${package} (${description})..."
                apt-get install -y "${package}" > /dev/null 2>&1 && print_success "${package} installé" || print_warning "Impossible d'installer ${package}"
            fi
        elif command -v yum &> /dev/null; then
            print_warning "Installation de ${package} (${description})..."
            yum install -y "${package}" > /dev/null 2>&1 && print_success "${package} installé" || print_warning "Impossible d'installer ${package}"
        fi
    done
}

# Générer un fichier de configuration d'exemple
generate_config() {
    print_section "Génération du fichier de configuration"
    
    cat > "${FRAMEWORK_DIR}/config/framework.conf" << 'EOF'
# Configuration du Framework d'Audit et Hardening
# Modifiez ces paramètres selon vos besoins

# Paramètres de scoring
SCORE_INITIAL=100
PENALTY_SYSCTL_CRITICAL=15
PENALTY_SSH_CRITICAL=20
PENALTY_PAM_CRITICAL=15

# Paramètres de hardening
BACKUP_CONFIGS=true
VALIDATE_CHANGES=true
RESTART_SERVICES=true

# Paramètres de logging
LOG_LEVEL="INFO"
LOG_DIR="./logs"
REPORT_DIR="./reports"

# Paramètres de sécurité
SSH_MAX_AUTH_TRIES=3
SSH_MAX_SESSIONS=5
PAM_PASSWORD_MIN_LENGTH=12
PAM_PASSWORD_EXPIRY_DAYS=90

# Paramètres réseau (pour offensive)
ARP_SCAN_TIMEOUT=1
PING_TIMEOUT=1
NETWORK_SCAN_RANGE=10

EOF
    
    print_success "Fichier de configuration généré: config/framework.conf"
}

# Tester l'installation
test_installation() {
    print_section "Test de l'installation"
    
    # Vérifier que le script principal existe et est exécutable
    if [[ -x "${FRAMEWORK_DIR}/framework.sh" ]]; then
        print_success "Script principal exécutable"
    else
        print_error "Script principal non exécutable"
        return 1
    fi
    
    # Vérifier que les modules existent
    local module_count=$(find "${FRAMEWORK_DIR}/modules" -name "*.sh" -type f | wc -l)
    if [[ ${module_count} -gt 0 ]]; then
        print_success "${module_count} modules détectés"
    else
        print_error "Aucun module détecté"
        return 1
    fi
    
    # Tester l'exécution du script principal (--help)
    if "${FRAMEWORK_DIR}/framework.sh" --help > /dev/null 2>&1; then
        print_success "Script principal fonctionnel"
    else
        print_warning "Le script principal peut avoir besoin de privilèges root"
    fi
}

# Afficher le résumé
print_summary() {
    print_section "Résumé de l'installation"
    
    echo -e "\n${GREEN}Installation terminée avec succès!${NC}\n"
    
    echo "Prochaines étapes:"
    echo "1. Consulter la documentation: ${FRAMEWORK_DIR}/README.md"
    echo "2. Exécuter un scan initial:"
    echo "   sudo ${FRAMEWORK_DIR}/framework.sh --mode scan"
    echo "3. Simuler un hardening:"
    echo "   sudo ${FRAMEWORK_DIR}/framework.sh --mode hardening --dry-run"
    echo "4. Appliquer le hardening:"
    echo "   sudo ${FRAMEWORK_DIR}/framework.sh --mode hardening"
    echo ""
    echo "Pour plus d'aide:"
    echo "   ${FRAMEWORK_DIR}/framework.sh --help"
    echo ""
}

# ============================================================================
# MAIN
# ============================================================================

main() {
    print_header
    
    # Exécuter les étapes d'installation
    check_root
    check_dependencies
    create_directories
    setup_permissions
    install_optional_packages
    generate_config
    test_installation
    print_summary
}

# Exécuter main
main "$@"
