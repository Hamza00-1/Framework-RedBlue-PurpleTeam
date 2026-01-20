# Documentation Technique - Framework d'Audit et Hardening

## Architecture Interne

### Vue d'Ensemble

Le framework suit une architecture **modulaire en couches** :

```
┌─────────────────────────────────────────┐
│      Interface Utilisateur (CLI)        │
│  (framework.sh - Script Principal)      │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│    Orchestrateur de Modules             │
│  (Chargement, Exécution, Agrégation)    │
└─────────────────────────────────────────┘
                    ↓
        ┌───────────┬───────────┬────────────┐
        ↓           ↓           ↓            ↓
    ┌────────┐ ┌────────┐ ┌──────────┐ ┌──────────┐
    │ Scan   │ │Hardening│ │Offensive │ │ Reporting│
    │Modules │ │Modules  │ │ Modules  │ │ Modules  │
    └────────┘ └────────┘ └──────────┘ └──────────┘
```

### Flux d'Exécution

#### Mode SCAN

```
framework.sh --mode scan
    ↓
init_directories()
    ↓
run_scan_mode()
    ├─ load_module(audit_sysctl.sh)
    │  └─ main_scan() → déductions_sysctl
    ├─ load_module(audit_ssh.sh)
    │  └─ main_scan() → déductions_ssh
    ├─ load_module(audit_pam.sh)
    │  └─ main_scan() → déductions_pam
    ↓
total_deductions = Σ déductions
final_score = 100 - total_deductions
    ↓
Sauvegarde score dans /tmp/score_initial.txt
```

#### Mode HARDENING

```
framework.sh --mode hardening
    ↓
init_directories()
    ↓
run_hardening_mode()
    ├─ backup_configs()
    │  └─ Sauvegarde /etc/sysctl.conf, /etc/ssh/sshd_config, etc.
    ├─ load_module(fix_sysctl.sh)
    │  └─ main_hardening() → Modifications Sysctl
    ├─ load_module(fix_ssh.sh)
    │  └─ main_hardening() → Modifications SSH
    ├─ load_module(fix_pam.sh)
    │  └─ main_hardening() → Modifications PAM
    ├─ run_scan_mode() [RE-SCAN]
    │  └─ Calcul du nouveau score
    ↓
Sauvegarde score final dans /tmp/score_final.txt
```

#### Mode OFFENSIVE

```
framework.sh --mode offensive
    ↓
init_directories()
    ↓
run_offensive_mode()
    ├─ load_module(pivot_sim.sh)
    │  └─ main_offensive() → Simulation de pivot
    ├─ load_module(arp_sniff.sh)
    │  └─ main_offensive() → Simulation de sniffing ARP
    ↓
Génération de rapports d'attaque
```

---

## Système de Modules

### Structure d'un Module de Scan

Chaque module de scan doit exporter une fonction `main_scan()` qui :

1. **Vérifie** les paramètres de sécurité
2. **Calcule** les déductions en points
3. **Retourne** le nombre total de déductions

**Template :**

```bash
#!/bin/bash

# Configuration
PARAM_1="valeur_attendue"
PARAM_2="valeur_attendue"

# Fonction de vérification
check_param() {
    local param="$1"
    local expected="$2"
    local penalty="$3"
    
    local current=$(get_value "${param}")
    
    if [[ "${current}" == "${expected}" ]]; then
        echo -e "  ${GREEN}✓${NC} ${param} = ${current} (OK)"
        return 0
    else
        echo -e "  ${RED}✗${NC} ${param} = ${current} (Attendu: ${expected}) [-${penalty}pts]"
        return "${penalty}"
    fi
}

# Fonction principale
main_scan() {
    local total_deductions=0
    
    echo -e "\n${CYAN}[AUDIT MODULE] Description${NC}\n"
    
    check_param "param1" "${PARAM_1}" 10
    if [[ $? -ne 0 ]]; then
        total_deductions=$(( total_deductions + 10 ))
    fi
    
    echo -e "\n${YELLOW}Déductions totales: ${total_deductions} points${NC}\n"
    
    echo "${total_deductions}"
}

export -f main_scan
```

### Structure d'un Module de Hardening

Chaque module de hardening doit exporter une fonction `main_hardening()` qui :

1. **Accepte** un paramètre optionnel pour le mode dry-run
2. **Applique** les correctifs
3. **Persiste** les modifications
4. **Valide** les changements

**Template :**

```bash
#!/bin/bash

# Configuration
CONFIG_FILE="/etc/config/file"

# Fonction d'application
apply_fix() {
    local param="$1"
    local value="$2"
    local dry_run="${3:-false}"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "  ${YELLOW}[DRY-RUN]${NC} Appliquerait: ${param} = ${value}"
        return 0
    fi
    
    # Application réelle
    echo "${param}=${value}" >> "${CONFIG_FILE}"
    echo -e "  ${GREEN}✓${NC} Appliqué: ${param} = ${value}"
}

# Fonction principale
main_hardening() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}[HARDENING MODULE] Description${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "${YELLOW}Mode DRY-RUN${NC}\n"
    fi
    
    apply_fix "param1" "valeur1" "${dry_run}"
    apply_fix "param2" "valeur2" "${dry_run}"
    
    echo -e "\n${YELLOW}Hardening terminé${NC}\n"
}

export -f main_hardening
```

### Structure d'un Module d'Offensive

Chaque module d'offensive doit exporter une fonction `main_offensive()` qui :

1. **Simule** une attaque ou une vulnérabilité
2. **Génère** un rapport
3. **Ne cause pas de dommages** au système

**Template :**

```bash
#!/bin/bash

# Fonction principale
main_offensive() {
    echo -e "\n${CYAN}[OFFENSIVE MODULE] Description${NC}\n"
    
    echo -e "${YELLOW}Cette simulation teste...${NC}"
    echo -e "${YELLOW}Aucune action malveillante ne sera effectuée.${NC}\n"
    
    # Simulations...
    
    echo -e "${GREEN}✓${NC} Rapport généré"
}

export -f main_offensive
```

---

## Système de Scoring

### Calcul du Score

```
Score Final = Score Initial - Σ(Déductions)
Score Initial = 100 points

Où:
- Déductions = points retirés pour chaque vulnérabilité détectée
- Chaque vulnérabilité a une pénalité associée (5-20 points)
```

### Exemple de Calcul

```
Score Initial: 100 points

Audit Sysctl:
  - tcp_syncookies non activé: -15 pts
  - randomize_va_space non activé: -15 pts
  Sous-total: -30 pts

Audit SSH:
  - PasswordAuthentication activé: -15 pts
  Sous-total: -15 pts

Audit PAM:
  - Complexité non configurée: -15 pts
  Sous-total: -15 pts

Total Déductions: -60 pts
Score Final: 100 - 60 = 40/100
```

### Interprétation

| Score | Niveau | Action |
|-------|--------|--------|
| 90-100 | Excellent | Maintenir |
| 70-89 | Bon | Amélioration mineure |
| 50-69 | Moyen | Hardening recommandé |
| 30-49 | Faible | Hardening urgent |
| < 30 | Critique | Action immédiate |

---

## Gestion des Fichiers de Configuration

### Fichiers Critiques Sauvegardés

```
/etc/sysctl.conf                    → Paramètres noyau
/etc/ssh/sshd_config                → Configuration SSH
/etc/pam.d/common-password          → Politique de mots de passe
/etc/pam.d/common-auth              → Authentification
/etc/security/limits.conf           → Limites de ressources
```

### Structure des Sauvegardes

```
backups/
├── backup_20250102_143022/
│   ├── sysctl.conf
│   ├── sshd_config
│   ├── common-password
│   ├── common-auth
│   └── limits.conf
├── backup_20250102_150530/
│   ├── sysctl.conf
│   ├── sshd_config
│   └── ...
```

### Restauration

```bash
# Identifier la sauvegarde
ls -la /home/ubuntu/framework_redblue/backups/

# Restaurer
sudo cp backups/backup_YYYYMMDD_HHMMSS/sshd_config /etc/ssh/
sudo cp backups/backup_YYYYMMDD_HHMMSS/sysctl.conf /etc/

# Redémarrer les services
sudo systemctl restart ssh
sudo sysctl -p
```

---

## Logging et Reporting

### Fichiers de Log

```
logs/audit_YYYYMMDD_HHMMSS.log
```

**Contenu :**
- Horodatage de chaque opération
- Résultats des vérifications
- Erreurs rencontrées
- Scores calculés

### Fichiers de Rapport

```
reports/report_YYYYMMDD_HHMMSS.md
```

**Contenu :**
- Score initial et final
- Amélioration en points
- Modules exécutés
- Recommandations

### Fichiers Temporaires

```
/tmp/score_initial.txt          → Score avant hardening
/tmp/score_final.txt            → Score après hardening
/tmp/pivot_report.txt           → Rapport de pivot local
/tmp/arp_sniff_report.txt       → Rapport de sniffing ARP
```

---

## Extension du Framework

### Ajouter un Nouveau Module de Scan

1. **Créer le fichier :**

```bash
cat > modules/scan/audit_custom.sh << 'EOF'
#!/bin/bash

main_scan() {
    local deductions=0
    
    echo -e "\n${CYAN}[AUDIT CUSTOM] Vérification personnalisée${NC}\n"
    
    # Votre logique d'audit
    
    echo "${deductions}"
}

export -f main_scan
EOF

chmod +x modules/scan/audit_custom.sh
```

2. **Le module sera automatiquement chargé** lors de l'exécution du framework.

### Ajouter un Nouveau Module de Hardening

1. **Créer le fichier :**

```bash
cat > modules/hardening/fix_custom.sh << 'EOF'
#!/bin/bash

main_hardening() {
    local dry_run="${1:-false}"
    
    echo -e "\n${CYAN}[HARDENING CUSTOM] Correctifs personnalisés${NC}\n"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        echo -e "${YELLOW}Mode DRY-RUN${NC}\n"
    fi
    
    # Votre logique de hardening
    
    echo -e "\n${YELLOW}Hardening personnalisé terminé${NC}\n"
}

export -f main_hardening
EOF

chmod +x modules/hardening/fix_custom.sh
```

2. **Le module sera automatiquement chargé** lors de l'exécution du framework.

### Ajouter un Nouveau Module d'Offensive

1. **Créer le fichier :**

```bash
cat > modules/offensive/custom_attack.sh << 'EOF'
#!/bin/bash

main_offensive() {
    echo -e "\n${CYAN}[OFFENSIVE CUSTOM] Simulation personnalisée${NC}\n"
    
    # Votre logique de simulation
    
    echo -e "${GREEN}✓${NC} Simulation terminée"
}

export -f main_offensive
EOF

chmod +x modules/offensive/custom_attack.sh
```

2. **Le module sera automatiquement chargé** lors de l'exécution du framework.

---

## Variables Globales Disponibles

Dans tous les modules, les variables suivantes sont disponibles :

```bash
# Répertoires
SCRIPT_DIR          # Répertoire du framework
MODULES_DIR         # Répertoire des modules
LOGS_DIR            # Répertoire des logs
REPORTS_DIR         # Répertoire des rapports
BACKUPS_DIR         # Répertoire des sauvegardes

# Fichiers
SCORE_INITIAL_FILE  # /tmp/score_initial.txt
SCORE_FINAL_FILE    # /tmp/score_final.txt
AUDIT_LOG           # Fichier de log courant

# Couleurs
RED                 # Code couleur rouge
GREEN               # Code couleur vert
YELLOW              # Code couleur jaune
BLUE                # Code couleur bleu
CYAN                # Code couleur cyan
NC                  # Pas de couleur
```

### Fonctions Utilitaires Disponibles

```bash
# Logging
log_info "Message informatif"
log_success "Message de succès"
log_warning "Message d'avertissement"
log_error "Message d'erreur"
log_section "Titre de section"

# Autres
check_root          # Vérifier les privilèges root
init_directories    # Initialiser les répertoires
load_module "path"  # Charger un module
```

---

## Bonnes Pratiques de Développement

### 1. Nommage des Modules

- **Scan :** `audit_<component>.sh` (ex: `audit_sysctl.sh`)
- **Hardening :** `fix_<component>.sh` (ex: `fix_sysctl.sh`)
- **Offensive :** `<attack_type>.sh` (ex: `pivot_sim.sh`)

### 2. Structure du Code

```bash
#!/bin/bash

# 1. En-tête avec description
################################################################################
# Module Description
# Auteur: Nom
# Date: Date
################################################################################

# 2. Configuration
PARAM_1="valeur"
PARAM_2="valeur"

# 3. Fonctions
function_1() { ... }
function_2() { ... }

# 4. Fonction principale
main_scan() { ... }

# 5. Export
export -f main_scan
```

### 3. Gestion des Erreurs

```bash
# Vérifier les fichiers
if [[ ! -f "${file}" ]]; then
    echo -e "  ${RED}✗${NC} Fichier non trouvé"
    return 1
fi

# Vérifier les commandes
if ! command -v sysctl &> /dev/null; then
    echo -e "  ${YELLOW}!${NC} sysctl non disponible"
    return 5
fi

# Vérifier les résultats
if ! sysctl -p > /dev/null 2>&1; then
    echo -e "  ${RED}✗${NC} Erreur lors du rechargement"
    return 1
fi
```

### 4. Logging

```bash
# Utiliser les fonctions de logging
log_info "Début de l'opération"
log_success "Opération réussie"
log_warning "Attention: quelque chose"
log_error "Erreur: problème"

# Tous les logs sont automatiquement sauvegardés
```

### 5. Couleurs et Formatage

```bash
# Utiliser les codes couleur
echo -e "  ${GREEN}✓${NC} Succès"
echo -e "  ${RED}✗${NC} Erreur"
echo -e "  ${YELLOW}!${NC} Avertissement"
echo -e "  ${CYAN}[INFO]${NC} Information"

# Sections
echo -e "\n${CYAN}[MODULE] Titre${NC}\n"
```

---

## Performance et Optimisation

### Considérations de Performance

1. **Minimiser les appels système** - Grouper les opérations
2. **Utiliser des variables locales** - Réduire les appels de fonction
3. **Éviter les boucles inutiles** - Utiliser `grep`, `awk`, `sed`
4. **Cacher les erreurs** - Rediriger vers `/dev/null`

### Exemple d'Optimisation

```bash
# ❌ Lent - Appels multiples
for param in "${!PARAMS[@]}"; do
    sysctl -n "${param}"
done

# ✅ Rapide - Appel unique
sysctl -a | grep -E "param1|param2|param3"
```

---

## Dépannage et Debugging

### Mode Verbose

```bash
# Activer le mode verbose
set -x  # Affiche chaque commande
set -v  # Affiche chaque ligne

# Désactiver
set +x
set +v
```

### Vérifier les Modules

```bash
# Lister les modules chargés
declare -F | grep main_

# Vérifier la syntaxe
bash -n modules/scan/audit_custom.sh

# Tester un module
source modules/scan/audit_custom.sh
main_scan
```

### Analyser les Logs

```bash
# Afficher les erreurs
grep "ERROR\|✗" /home/ubuntu/framework_redblue/logs/audit_*.log

# Afficher les succès
grep "✓" /home/ubuntu/framework_redblue/logs/audit_*.log

# Compter les occurrences
grep -c "✗" /home/ubuntu/framework_redblue/logs/audit_*.log
```

---

## Sécurité du Framework

### Points Importants

1. **Vérifier les privilèges root** - Toujours vérifier avant les modifications
2. **Valider les fichiers** - Vérifier la syntaxe avant d'appliquer
3. **Créer des sauvegardes** - Toujours sauvegarder avant modification
4. **Limiter les permissions** - `chmod 700` sur les répertoires sensibles
5. **Auditer les modifications** - Conserver les logs

### Exemple de Validation

```bash
# Valider SSH config avant redémarrage
if sshd -t > /dev/null 2>&1; then
    systemctl restart ssh
else
    echo "Erreur de configuration SSH"
    restore_backup
fi
```

---

## Conclusion

Le framework est conçu pour être **modulaire, extensible et sécurisé**. 

Suivez les bonnes pratiques et vous pourrez facilement ajouter de nouveaux modules et fonctionnalités.

Pour toute question, consultez la documentation principale (README.md) ou le guide de démarrage rapide (QUICKSTART.md).
