#!/bin/bash
# Framework Complet d'Audit et Hardening (Version Corrigée Affichage)
# Projet 5 - Cybersécurité Shell

set -u

# --- CONFIGURATION ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULES_DIR="${SCRIPT_DIR}/modules"
LOGS_DIR="${SCRIPT_DIR}/logs"
REPORTS_DIR="${SCRIPT_DIR}/reports"
BACKUPS_DIR="${SCRIPT_DIR}/backups"
SCORE_INITIAL_FILE="/tmp/score_initial.txt"
SCORE_FINAL_FILE="/tmp/score_final.txt"

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# --- FONCTIONS UTILITAIRES ---
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[v]${NC} $1"; }
log_section() { 
    echo -e "\n${CYAN}════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}$1${NC}" 
    echo -e "${CYAN}════════════════════════════════════════════════════════════${NC}\n"
}
init_directories() { mkdir -p "$LOGS_DIR" "$REPORTS_DIR" "$BACKUPS_DIR"; }

load_module() {
    local module_path="$1"
    if [ -f "$module_path" ]; then
        source "$module_path"
        return 0
    fi
    return 1
}

# --- MODE SCAN (AUDIT) CORRIGÉ ---
run_scan_mode() {
    log_section "MODE SCAN - AUDIT COMPLET DU SYSTÈME"
    local total_score=100
    local deductions=0
    
    # On cherche tous les scripts .sh
    for module in "${MODULES_DIR}"/scan/*.sh; do
        if [ -f "$module" ]; then
            log_info "Exécution du module: $(basename "$module")"
            
            # On charge le module
            source "$module"
            
            # On exécute main_scan et on capture TOUT (texte + score)
            OUTPUT=$(main_scan)
            
            # 1. On affiche le texte pour l'utilisateur (les lignes vertes/rouges)
            echo "$OUTPUT"
            
            # 2. On récupère juste la dernière ligne pour le score
            MODULE_SCORE=$(echo "$OUTPUT" | tail -n 1)
            
            # Si c'est un nombre, on l'ajoute aux déductions
            # (Compatible vieux bash sans regex complexe)
            case $MODULE_SCORE in
                ''|*[!0-9]*) ;; # Pas un nombre, on ignore
                *) deductions=$((deductions + MODULE_SCORE)) ;;
            esac
        fi
    done
    
    local final_score=$((total_score - deductions))
    if [ $final_score -lt 0 ]; then final_score=0; fi
    
    echo "$final_score" > "$SCORE_INITIAL_FILE"
    log_success "Scan terminé. Score: ${final_score}/100"
    log_info "Score sauvegardé dans: ${SCORE_INITIAL_FILE}"
}

# --- MODE HARDENING ---
run_hardening_mode() {
    log_section "MODE HARDENING - APPLICATION DES CORRECTIFS"
    local dry_run="$1"
    
    # Backup rapide
    cp /etc/ssh/sshd_config "${BACKUPS_DIR}/sshd_config.bak" 2>/dev/null
    
    for module in "${MODULES_DIR}"/hardening/*.sh; do
        if [ -f "$module" ]; then
            log_info "Module: $(basename "$module")"
            source "$module"
            if [ "$dry_run" == "true" ]; then
                main_hardening "dry-run"
            else
                main_hardening
            fi
        fi
    done
    
    if [ "$dry_run" != "true" ]; then
        log_info "Relance du scan pour vérifier..."
        run_scan_mode
    fi
}

# --- MODE OFFENSIVE ---
run_offensive_mode() {
    log_section "MODE OFFENSIVE - SIMULATION D'ATTAQUE"
    for module in "${MODULES_DIR}"/offensive/*.sh; do
        if [ -f "$module" ]; then
            log_info "Module: $(basename "$module")"
            source "$module"
            main_offensive
        fi
    done
}

# --- MAIN ---
init_directories

case "$1" in
    --mode)
        MODE="$2"
        ;;
    *)
        echo "Usage: $0 --mode [scan|hardening|offensive]"
        exit 1
        ;;
esac

if [ "$MODE" == "scan" ]; then
    run_scan_mode
elif [ "$MODE" == "hardening" ]; then
    if [ "${3:-}" == "--dry-run" ]; then
        run_hardening_mode "true"
    else
        run_hardening_mode "false"
    fi
elif [ "$MODE" == "offensive" ]; then
    run_offensive_mode
fi

log_success "Exécution terminée avec succès!"
