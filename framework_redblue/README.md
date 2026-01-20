# Framework Complet d'Audit, Hardening et Attaque Contrôlée

## Projet 5 - Cybersécurité Shell

**Auteur:** Mohammed AIRAJ  
**Date:** 2025  
**Description:** Framework modulaire Red+Blue pour l'audit de sécurité, le durcissement automatisé et la simulation d'attaque contrôlée.

---

## Table des Matières

1. [Vue d'ensemble](#vue-densemble)
2. [Architecture](#architecture)
3. [Installation](#installation)
4. [Utilisation](#utilisation)
5. [Modes de Fonctionnement](#modes-de-fonctionnement)
6. [Structure des Modules](#structure-des-modules)
7. [Système de Scoring](#système-de-scoring)
8. [Exemples d'Utilisation](#exemples-dutilisation)
9. [Fichiers de Sortie](#fichiers-de-sortie)
10. [Dépannage](#dépannage)

---

## Vue d'ensemble

Ce framework fournit une solution complète pour :

- **Audit (Scan):** Détection automatique des vulnérabilités et des mauvaises configurations
- **Hardening:** Application automatisée des correctifs de sécurité
- **Offensive:** Simulation d'attaques internes contrôlées pour tester la résilience
- **Reporting:** Génération de rapports "avant/après" avec scoring

### Caractéristiques Principales

✓ Architecture modulaire en Bash  
✓ Système de scoring adaptatif  
✓ Audit dynamique de configuration (kernel, SSH, PAM)  
✓ Simulation d'attaque interne (pivot local, sniffing ARP)  
✓ Hardening automatisé basé sur scoring  
✓ Rapports détaillés "avant/après"  
✓ Sauvegardes automatiques des fichiers de configuration  

---

## Architecture

```
framework_redblue/
├── framework.sh                 # Script principal (orchestrateur)
├── modules/
│   ├── scan/                   # Modules d'audit
│   │   ├── audit_sysctl.sh    # Audit des paramètres noyau
│   │   ├── audit_ssh.sh       # Audit de la configuration SSH
│   │   └── audit_pam.sh       # Audit de l'authentification PAM
│   ├── hardening/              # Modules de durcissement
│   │   ├── fix_sysctl.sh      # Durcissement des paramètres noyau
│   │   ├── fix_ssh.sh         # Durcissement de SSH
│   │   └── fix_pam.sh         # Durcissement de PAM
│   └── offensive/              # Modules de simulation d'attaque
│       ├── pivot_sim.sh       # Simulation de pivot local
│       └── arp_sniff.sh       # Simulation de sniffing ARP
├── logs/                        # Journaux d'exécution
├── reports/                     # Rapports générés
├── backups/                     # Sauvegardes de configuration
├── config/                      # Fichiers de configuration
└── README.md                    # Cette documentation
```

---

## Installation

### Prérequis

- **Système d'exploitation:** Linux (Ubuntu, Debian, CentOS, etc.)
- **Privilèges:** Accès root (sudo)
- **Shell:** Bash 4.0 ou supérieur
- **Outils:** curl, sed, awk, grep, find, systemctl

### Étapes d'Installation

1. **Cloner ou télécharger le framework:**

```bash
cd /home/ubuntu
# Le framework est déjà créé dans /home/ubuntu/framework_redblue
```

2. **Vérifier les permissions:**

```bash
ls -la /home/ubuntu/framework_redblue/
```

3. **Tester l'installation:**

```bash
sudo /home/ubuntu/framework_redblue/framework.sh --help
```

---

## Utilisation

### Syntaxe Générale

```bash
sudo ./framework.sh --mode [scan|hardening|offensive|full] [OPTIONS]
```

### Options Disponibles

| Option | Description |
|--------|-------------|
| `--mode scan` | Exécute un audit complet du système |
| `--mode hardening` | Applique les correctifs de sécurité |
| `--mode offensive` | Lance une simulation d'attaque contrôlée |
| `--mode full` | Exécution complète (scan → hardening → scan final) |
| `--dry-run` | Simulation sans modification (pour hardening) |
| `--verbose` | Affichage détaillé |
| `--help` | Affiche l'aide |

---

## Modes de Fonctionnement

### 1. Mode SCAN (Audit)

**Objectif:** Évaluer la sécurité actuelle du système.

**Modules exécutés:**
- Audit Sysctl (paramètres noyau)
- Audit SSH (configuration serveur SSH)
- Audit PAM (authentification et politiques de mots de passe)

**Sortie:**
- Score de sécurité initial (0-100)
- Détails des vulnérabilités détectées
- Recommandations de correction

**Commande:**
```bash
sudo ./framework.sh --mode scan
```

### 2. Mode HARDENING (Durcissement)

**Objectif:** Appliquer automatiquement les correctifs de sécurité.

**Modules exécutés:**
- Durcissement Sysctl
- Durcissement SSH
- Durcissement PAM

**Actions effectuées:**
- Modification des paramètres du noyau
- Configuration sécurisée de SSH
- Mise en place de politiques d'authentification fortes
- Sauvegarde automatique des fichiers modifiés

**Commande:**
```bash
sudo ./framework.sh --mode hardening
```

**Mode Dry-Run (simulation):**
```bash
sudo ./framework.sh --mode hardening --dry-run
```

### 3. Mode OFFENSIVE (Simulation d'Attaque)

**Objectif:** Tester la résilience du système face aux attaques internes.

**Modules exécutés:**
- Simulation de Pivot Local
- Simulation de Sniffing ARP

**Tests effectués:**
- Analyse des permissions sensibles
- Recherche de clés SSH mal protégées
- Détection de binaires SUID/SGID
- Scan de réseau local
- Analyse des services vulnérables

**Commande:**
```bash
sudo ./framework.sh --mode offensive
```

### 4. Mode FULL (Complet)

**Objectif:** Exécution complète du cycle audit-hardening-validation.

**Étapes:**
1. Scan initial du système
2. Application des correctifs de hardening
3. Re-scan pour évaluation post-hardening
4. Génération d'un rapport "avant/après"

**Commande:**
```bash
sudo ./framework.sh --mode full
```

---

## Structure des Modules

### Module de Scan (Audit)

Chaque module de scan doit exporter une fonction `main_scan()` qui retourne le nombre de points de déduction.

**Format:**
```bash
main_scan() {
    local total_deductions=0
    
    # Vérifications...
    
    echo "${total_deductions}"
}

export -f main_scan
```

**Système de scoring:**
- Score initial: 100 points
- Chaque vulnérabilité détectée retire des points
- Score final = 100 - total des déductions

### Module de Hardening

Chaque module de hardening doit exporter une fonction `main_hardening()` qui accepte un paramètre optionnel pour le mode dry-run.

**Format:**
```bash
main_hardening() {
    local dry_run="${1:-false}"
    
    if [[ "${dry_run}" == "dry-run" ]]; then
        # Simulation
    else
        # Application réelle
    fi
}

export -f main_hardening
```

### Module d'Offensive

Chaque module d'offensive doit exporter une fonction `main_offensive()`.

**Format:**
```bash
main_offensive() {
    # Simulation d'attaque...
}

export -f main_offensive
```

---

## Système de Scoring

### Calcul du Score

```
Score = 100 - (Σ déductions pour chaque vulnérabilité)
```

### Déductions par Catégorie

#### Sysctl (Paramètres Noyau)
- `accept_source_route` non désactivé: -10 pts
- `tcp_syncookies` non activé: -15 pts
- `randomize_va_space` non activé: -15 pts
- Autres paramètres: -5 à -10 pts chacun

#### SSH
- `PermitRootLogin` non désactivé: -20 pts
- `PasswordAuthentication` non désactivé: -15 pts
- `X11Forwarding` non désactivé: -10 pts
- Autres paramètres: -5 à -15 pts chacun

#### PAM
- Complexité de mot de passe non configurée: -15 pts
- Verrouillage de compte non configuré: -15 pts
- Limites de ressources non configurées: -5 pts
- Politique d'expiration non configurée: -10 pts

### Interprétation du Score

| Score | Niveau de Sécurité | Recommandation |
|-------|-------------------|-----------------|
| 90-100 | Excellent | Maintenir la configuration |
| 70-89 | Bon | Appliquer quelques correctifs |
| 50-69 | Moyen | Hardening recommandé |
| 30-49 | Faible | Hardening urgent |
| < 30 | Critique | Action immédiate requise |

---

## Exemples d'Utilisation

### Exemple 1: Audit Simple

```bash
sudo /home/ubuntu/framework_redblue/framework.sh --mode scan
```

**Sortie attendue:**
```
[INFO] Répertoires initialisés.
[AUDIT SYSCTL] Vérification des paramètres du noyau
  ✓ net.ipv4.conf.all.accept_source_route = 0 (OK)
  ✗ net.ipv4.tcp_syncookies = 0 (Attendu: 1) [-15pts]
  ...
Déductions totales (Sysctl): 25 points

[AUDIT SSH] Vérification de la configuration SSH
  ✓ PermitRootLogin = no (OK)
  ✗ PasswordAuthentication = yes (Attendu: no) [-15pts]
  ...
Déductions totales (SSH): 15 points

Score Initial: 60/100
```

### Exemple 2: Simulation de Hardening (Dry-Run)

```bash
sudo /home/ubuntu/framework_redblue/framework.sh --mode hardening --dry-run
```

**Sortie attendue:**
```
[HARDENING SYSCTL] Application des correctifs de sécurité du noyau
Mode DRY-RUN: Aucune modification ne sera effectuée
  [DRY-RUN] Appliquerait: net.ipv4.tcp_syncookies = 1
  [DRY-RUN] Appliquerait: net.ipv4.conf.all.accept_source_route = 0
  ...
```

### Exemple 3: Hardening Réel

```bash
sudo /home/ubuntu/framework_redblue/framework.sh --mode hardening
```

**Étapes:**
1. Création des sauvegardes
2. Application des correctifs Sysctl
3. Application des correctifs SSH
4. Application des correctifs PAM
5. Re-scan du système
6. Génération du rapport

### Exemple 4: Cycle Complet

```bash
sudo /home/ubuntu/framework_redblue/framework.sh --mode full
```

**Résultat final:**
```
╔════════════════════════════════════════════════════════╗
║                    RÉSUMÉ DU RAPPORT                  ║
╚════════════════════════════════════════════════════════╝
Score Initial:     60/100
Score Final:       85/100
Amélioration:      +25 points
Rapport complet:   /home/ubuntu/framework_redblue/reports/report_20250102_143022.md
```

### Exemple 5: Simulation d'Attaque

```bash
sudo /home/ubuntu/framework_redblue/framework.sh --mode offensive
```

**Sortie:**
```
[OFFENSIVE] Simulation de Pivot Local
  ✓ Analyse des fichiers sensibles
  ✓ Recherche de clés SSH
  ✓ Analyse des binaires SUID/SGID
  ✓ Analyse des services vulnérables

[OFFENSIVE] Simulation de Sniffing ARP
  ✓ Collecte des informations réseau
  ✓ Analyse de la table ARP
  ✓ Scan ARP simulé
  ✓ Analyse des protocoles réseau
```

---

## Fichiers de Sortie

### Logs

Chemin: `/home/ubuntu/framework_redblue/logs/`

Format: `audit_YYYYMMDD_HHMMSS.log`

Contient:
- Toutes les opérations effectuées
- Les erreurs rencontrées
- Les scores calculés

### Rapports

Chemin: `/home/ubuntu/framework_redblue/reports/`

Format: `report_YYYYMMDD_HHMMSS.md`

Contient:
- Score initial et final
- Amélioration en points
- Taux d'amélioration
- Recommandations

### Sauvegardes

Chemin: `/home/ubuntu/framework_redblue/backups/`

Format: `backup_YYYYMMDD_HHMMSS/`

Contient:
- Copies des fichiers modifiés:
  - `/etc/sysctl.conf`
  - `/etc/ssh/sshd_config`
  - `/etc/pam.d/common-password`
  - `/etc/pam.d/common-auth`
  - `/etc/security/limits.conf`

### Fichiers Temporaires

- `/tmp/score_initial.txt` - Score avant hardening
- `/tmp/score_final.txt` - Score après hardening
- `/tmp/pivot_report.txt` - Rapport de simulation de pivot
- `/tmp/arp_sniff_report.txt` - Rapport de sniffing ARP

---

## Dépannage

### Problème: "Ce script doit être exécuté en tant que root"

**Solution:** Utiliser `sudo`
```bash
sudo ./framework.sh --mode scan
```

### Problème: "Module non trouvé"

**Solution:** Vérifier que les modules sont dans les bons répertoires
```bash
ls -la /home/ubuntu/framework_redblue/modules/scan/
ls -la /home/ubuntu/framework_redblue/modules/hardening/
ls -la /home/ubuntu/framework_redblue/modules/offensive/
```

### Problème: "Erreur lors du rechargement de sysctl"

**Solution:** Vérifier la syntaxe du fichier `/etc/sysctl.conf`
```bash
sudo sysctl -p
```

### Problème: "Erreur de configuration SSH"

**Solution:** Vérifier la sauvegarde et restaurer si nécessaire
```bash
sudo cp /home/ubuntu/framework_redblue/backups/backup_*/sshd_config /etc/ssh/sshd_config
sudo systemctl restart ssh
```

### Problème: Permissions insuffisantes

**Solution:** Vérifier les permissions des fichiers
```bash
chmod +x /home/ubuntu/framework_redblue/framework.sh
chmod +x /home/ubuntu/framework_redblue/modules/*/*.sh
```

---

## Recommandations d'Utilisation

1. **Avant le Hardening:**
   - Exécuter d'abord un scan pour évaluer la situation
   - Utiliser `--dry-run` pour prévisualiser les modifications

2. **Après le Hardening:**
   - Tester les services critiques (SSH, Apache, etc.)
   - Vérifier les logs pour les erreurs
   - Conserver les sauvegardes pour restauration d'urgence

3. **Maintenance Régulière:**
   - Exécuter des scans mensuels
   - Mettre à jour les modules en fonction des nouvelles vulnérabilités
   - Archiver les rapports pour audit

4. **Sécurité:**
   - Protéger l'accès au framework (permissions restrictives)
   - Conserver les sauvegardes dans un endroit sûr
   - Documenter toutes les modifications apportées

---

## Support et Contribution

Pour toute question ou contribution:
- Consulter la documentation fournie
- Vérifier les logs pour diagnostiquer les problèmes
- Adapter les modules selon vos besoins spécifiques

---

## Licence

Ce framework est fourni à titre éducatif pour le cours de Cybersécurité Shell.

---

**Dernière mise à jour:** 2025-01-02  
**Version:** 1.0
