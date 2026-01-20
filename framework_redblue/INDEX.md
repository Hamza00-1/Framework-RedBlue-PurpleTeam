# Index Complet du Framework

## Structure du Projet

```
framework_redblue/
├── framework.sh              ← Script principal (451 lignes)
├── install.sh               ← Script d'installation
├── README.md                ← Documentation complète
├── QUICKSTART.md            ← Guide de démarrage rapide
├── TECHNICAL.md             ← Documentation technique
├── INDEX.md                 ← Ce fichier
│
├── modules/
│   ├── scan/                ← Modules d'audit (Scan)
│   │   ├── audit_sysctl.sh  ← Audit des paramètres noyau (80 lignes)
│   │   ├── audit_ssh.sh     ← Audit de SSH (96 lignes)
│   │   └── audit_pam.sh     ← Audit de PAM (162 lignes)
│   │
│   ├── hardening/           ← Modules de durcissement
│   │   ├── fix_sysctl.sh    ← Hardening Sysctl (132 lignes)
│   │   ├── fix_ssh.sh       ← Hardening SSH (154 lignes)
│   │   └── fix_pam.sh       ← Hardening PAM (211 lignes)
│   │
│   └── offensive/           ← Modules de simulation d'attaque
│       ├── pivot_sim.sh     ← Simulation de pivot local (202 lignes)
│       └── arp_sniff.sh     ← Simulation de sniffing ARP (188 lignes)
│
├── logs/                    ← Logs d'exécution
│   └── audit_YYYYMMDD_HHMMSS.log
│
├── reports/                 ← Rapports générés
│   └── report_YYYYMMDD_HHMMSS.md
│
├── backups/                 ← Sauvegardes de configuration
│   └── backup_YYYYMMDD_HHMMSS/
│
└── config/                  ← Fichiers de configuration
    └── framework.conf
```

## Fichiers Principaux

### 1. framework.sh (Script Principal)
**Rôle:** Orchestrateur central du framework
**Fonctionnalités:**
- Interface CLI avec gestion des modes (scan, hardening, offensive, full)
- Chargement et exécution des modules
- Gestion des logs et des rapports
- Système de scoring
- Gestion des sauvegardes

**Commandes:**
```bash
sudo ./framework.sh --mode scan
sudo ./framework.sh --mode hardening [--dry-run]
sudo ./framework.sh --mode offensive
sudo ./framework.sh --mode full
```

### 2. install.sh (Script d'Installation)
**Rôle:** Configuration initiale du framework
**Actions:**
- Vérification des dépendances
- Création des répertoires
- Configuration des permissions
- Installation des paquets optionnels
- Tests de validation

**Commande:**
```bash
sudo ./install.sh
```

### 3. README.md (Documentation Complète)
**Contenu:**
- Vue d'ensemble du projet
- Architecture détaillée
- Instructions d'installation
- Guide d'utilisation complet
- Système de scoring expliqué
- Dépannage

### 4. QUICKSTART.md (Guide Rapide)
**Contenu:**
- Installation rapide
- Exemples pratiques
- Workflow recommandé
- Conseils de sécurité
- Dépannage rapide

### 5. TECHNICAL.md (Documentation Technique)
**Contenu:**
- Architecture interne
- Flux d'exécution
- Structure des modules
- Système de scoring détaillé
- Guide d'extension
- Bonnes pratiques

## Modules de Scan (Audit)

### audit_sysctl.sh
**Vérifie:** Paramètres critiques du noyau
**Paramètres contrôlés:**
- accept_source_route (doit être 0)
- tcp_syncookies (doit être 1)
- randomize_va_space (doit être 2)
- Et 10 autres paramètres critiques

**Déductions:** 5-15 points par paramètre

### audit_ssh.sh
**Vérifie:** Configuration du serveur SSH
**Paramètres contrôlés:**
- PermitRootLogin (doit être no)
- PasswordAuthentication (doit être no)
- X11Forwarding (doit être no)
- Et 7 autres paramètres critiques

**Déductions:** 5-20 points par paramètre

### audit_pam.sh
**Vérifie:** Configuration d'authentification PAM
**Aspects vérifiés:**
- Complexité des mots de passe
- Verrouillage de compte
- Limites de ressources
- Politique d'expiration

**Déductions:** 5-15 points par aspect

## Modules de Hardening

### fix_sysctl.sh
**Applique:**
- Désactivation des redirections ICMP
- Activation de la protection SYN flood
- Activation de l'ASLR (Address Space Layout Randomization)
- Et 10 autres paramètres de sécurité

**Fichier modifié:** `/etc/sysctl.conf` et `/etc/sysctl.d/99-hardening.conf`

### fix_ssh.sh
**Applique:**
- Désactivation de l'authentification par mot de passe
- Désactivation du login root
- Configuration des timeouts
- Et 7 autres paramètres de sécurité

**Fichier modifié:** `/etc/ssh/sshd_config`
**Sauvegarde:** Créée avant modification

### fix_pam.sh
**Applique:**
- Configuration de la complexité des mots de passe
- Mise en place du verrouillage de compte
- Configuration des limites de ressources
- Configuration des politiques d'expiration

**Fichiers modifiés:**
- `/etc/security/pwquality.conf`
- `/etc/security/faillock.conf`
- `/etc/security/limits.conf`
- `/etc/login.defs`

## Modules d'Offensive

### pivot_sim.sh
**Simule:**
- Analyse des permissions sensibles
- Recherche de clés SSH mal protégées
- Détection de binaires SUID/SGID
- Analyse des services vulnérables
- Tentatives de pivot local

**Rapport:** `/tmp/pivot_report.txt`

### arp_sniff.sh
**Simule:**
- Collecte des informations réseau
- Analyse de la table ARP locale
- Scan ARP du réseau
- Analyse des protocoles réseau
- Détection des VLANs
- Analyse des statistiques de trafic

**Rapport:** `/tmp/arp_sniff_report.txt`

## Fichiers de Sortie

### Logs
**Localisation:** `logs/audit_YYYYMMDD_HHMMSS.log`
**Contenu:**
- Horodatage des opérations
- Résultats des vérifications
- Erreurs rencontrées
- Scores calculés

### Rapports
**Localisation:** `reports/report_YYYYMMDD_HHMMSS.md`
**Contenu:**
- Score initial et final
- Amélioration en points
- Modules exécutés
- Recommandations

### Sauvegardes
**Localisation:** `backups/backup_YYYYMMDD_HHMMSS/`
**Fichiers:**
- sysctl.conf
- sshd_config
- common-password
- common-auth
- limits.conf

## Fichiers Temporaires

| Fichier | Contenu |
|---------|---------|
| `/tmp/score_initial.txt` | Score avant hardening |
| `/tmp/score_final.txt` | Score après hardening |
| `/tmp/pivot_report.txt` | Rapport de simulation de pivot |
| `/tmp/arp_sniff_report.txt` | Rapport de sniffing ARP |

## Statistiques du Projet

| Métrique | Valeur |
|----------|--------|
| Nombre de fichiers | 13 |
| Nombre de modules | 8 |
| Lignes de code total | 1676 |
| Taille du projet | 156 KB |
| Modules de scan | 3 |
| Modules de hardening | 3 |
| Modules d'offensive | 2 |

## Flux de Travail Recommandé

### Jour 1: Évaluation
1. Lire la documentation (README.md)
2. Exécuter un audit initial (`--mode scan`)
3. Consulter les résultats

### Jour 2: Préparation
1. Consulter QUICKSTART.md
2. Simuler le hardening (`--mode hardening --dry-run`)
3. Vérifier les modifications proposées

### Jour 3: Application
1. Appliquer le hardening (`--mode hardening`)
2. Tester les services
3. Consulter les rapports

### Jour 4: Validation
1. Simuler une attaque (`--mode offensive`)
2. Analyser les résultats
3. Exécuter un cycle complet (`--mode full`)

## Commandes Utiles

### Audit
```bash
sudo ./framework.sh --mode scan
```

### Hardening (Simulation)
```bash
sudo ./framework.sh --mode hardening --dry-run
```

### Hardening (Réel)
```bash
sudo ./framework.sh --mode hardening
```

### Offensive
```bash
sudo ./framework.sh --mode offensive
```

### Cycle Complet
```bash
sudo ./framework.sh --mode full
```

### Aide
```bash
./framework.sh --help
```

### Installation
```bash
sudo ./install.sh
```

## Consultation des Résultats

### Logs
```bash
tail -f /home/ubuntu/framework_redblue/logs/audit_*.log
```

### Rapports
```bash
cat /home/ubuntu/framework_redblue/reports/report_*.md
```

### Scores
```bash
cat /tmp/score_initial.txt
cat /tmp/score_final.txt
```

### Rapports d'Attaque
```bash
cat /tmp/pivot_report.txt
cat /tmp/arp_sniff_report.txt
```

## Restauration en Cas de Problème

```bash
# Identifier la sauvegarde
ls -la /home/ubuntu/framework_redblue/backups/

# Restaurer les fichiers
sudo cp /home/ubuntu/framework_redblue/backups/backup_YYYYMMDD_HHMMSS/* /etc/

# Redémarrer les services
sudo systemctl restart ssh
sudo sysctl -p
```

## Support et Documentation

- **Documentation Complète:** README.md
- **Guide Rapide:** QUICKSTART.md
- **Documentation Technique:** TECHNICAL.md
- **Ce fichier:** INDEX.md

## Licence et Auteur

**Auteur:** Mohammed AIRAJ
**Projet:** Cybersécurité Shell - Projet 5
**Date:** 2025
**Licence:** Éducatif

---

**Dernière mise à jour:** 2025-01-02
**Version:** 1.0
