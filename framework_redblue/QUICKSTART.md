# Guide de Démarrage Rapide

## Framework d'Audit, Hardening et Attaque Contrôlée (Projet 5)

---

## Installation Rapide

```bash
# 1. Accéder au répertoire du framework
cd /home/ubuntu/framework_redblue

# 2. Rendre les scripts exécutables (déjà fait)
chmod +x framework.sh install.sh modules/*/*.sh

# 3. (Optionnel) Exécuter l'installation complète
sudo ./install.sh
```

---

## Utilisation Basique

### 1. Audit du Système (Scan)

Évaluer la sécurité actuelle du système :

```bash
sudo ./framework.sh --mode scan
```

**Résultat :** Score de sécurité initial (0-100)

### 2. Simulation du Hardening (Dry-Run)

Voir ce qui serait modifié sans rien changer :

```bash
sudo ./framework.sh --mode hardening --dry-run
```

**Résultat :** Aperçu des modifications proposées

### 3. Application du Hardening

Appliquer les correctifs de sécurité :

```bash
sudo ./framework.sh --mode hardening
```

**Résultat :** 
- Modifications appliquées
- Nouveau score calculé
- Sauvegardes créées

### 4. Simulation d'Attaque

Tester la résilience du système :

```bash
sudo ./framework.sh --mode offensive
```

**Résultat :** Rapports de vulnérabilités détectées

### 5. Cycle Complet

Audit → Hardening → Validation :

```bash
sudo ./framework.sh --mode full
```

**Résultat :** 
- Rapport "avant/après"
- Score initial et final
- Amélioration en points

---

## Exemples Pratiques

### Exemple 1 : Audit Initial

```bash
$ sudo ./framework.sh --mode scan

[✓] Répertoires initialisés.
════════════════════════════════════════════════════════════
MODE SCAN - AUDIT COMPLET DU SYSTÈME
════════════════════════════════════════════════════════════

[AUDIT SYSCTL] Vérification des paramètres du noyau
  ✓ net.ipv4.conf.all.accept_source_route = 0 (OK)
  ✗ net.ipv4.tcp_syncookies = 0 (Attendu: 1) [-15pts]
  ...

[AUDIT SSH] Vérification de la configuration SSH
  ✓ PermitRootLogin = no (OK)
  ✗ PasswordAuthentication = yes (Attendu: no) [-15pts]
  ...

[AUDIT PAM] Vérification de la configuration PAM
  ✗ Module de complexité de mot de passe non détecté [-15pts]
  ...

✓ Scan terminé. Score: 60/100
✓ Score sauvegardé dans: /tmp/score_initial.txt
✓ Exécution terminée avec succès!
```

### Exemple 2 : Simulation Avant Hardening

```bash
$ sudo ./framework.sh --mode hardening --dry-run

[HARDENING SYSCTL] Application des correctifs de sécurité du noyau
Mode DRY-RUN: Aucune modification ne sera effectuée

  [DRY-RUN] Appliquerait: net.ipv4.tcp_syncookies = 1
  [DRY-RUN] Appliquerait: net.ipv4.conf.all.accept_source_route = 0
  [DRY-RUN] Appliquerait: net.ipv4.conf.all.send_redirects = 0
  ...

[HARDENING SSH] Application des correctifs de sécurité SSH
Mode DRY-RUN: Aucune modification ne sera effectuée

  [DRY-RUN] Appliquerait: PermitRootLogin no
  [DRY-RUN] Appliquerait: PasswordAuthentication no
  ...

[HARDENING PAM] Application des correctifs d'authentification
Mode DRY-RUN: Aucune modification ne sera effectuée

  [DRY-RUN] Configurerait la complexité des mots de passe
  [DRY-RUN] Configurerait le verrouillage de compte
  ...
```

### Exemple 3 : Hardening Réel

```bash
$ sudo ./framework.sh --mode hardening

[HARDENING SYSCTL] Application des correctifs de sécurité du noyau
  ✓ Appliqué: net.ipv4.tcp_syncookies = 1
  ✓ Persisté: net.ipv4.tcp_syncookies = 1
  ✓ Appliqué: net.ipv4.conf.all.accept_source_route = 0
  ...
✓ Configuration sysctl rechargée

[HARDENING SSH] Application des correctifs de sécurité SSH
✓ Sauvegarde créée: /etc/ssh/sshd_config.backup.20250102_165200
  ✓ Mis à jour: PermitRootLogin no
  ✓ Ajouté: PasswordAuthentication no
  ...
✓ Configuration SSH valide
✓ Service SSH redémarré

[HARDENING PAM] Application des correctifs d'authentification
  ✓ Configuration pwquality appliquée
  ✓ Configuration faillock appliquée
  ✓ Limite de sessions simultanées configurée
  ...

Re-scan du système pour évaluation post-hardening...
[AUDIT SYSCTL] Vérification des paramètres du noyau
  ✓ net.ipv4.tcp_syncookies = 1 (OK)
  ...

✓ Scan terminé. Score: 85/100
✓ Score final sauvegardé.

╔════════════════════════════════════════════════════════════╗
║                    RÉSUMÉ DU RAPPORT                      ║
╚════════════════════════════════════════════════════════════╝
Score Initial:     60/100
Score Final:       85/100
Amélioration:      +25 points
Rapport complet:   /home/ubuntu/framework_redblue/reports/report_20250102_165200.md
```

### Exemple 4 : Simulation d'Attaque

```bash
$ sudo ./framework.sh --mode offensive

[OFFENSIVE] Simulation de Pivot Local
Cette simulation teste les vecteurs d'attaque locaux.
Aucune action malveillante ne sera effectuée.

[PIVOT] Analyse des fichiers sensibles...
  ✓ Fichier: /etc/passwd
  ✓ Fichier: /etc/shadow
  ✓ Fichier: /etc/sudoers
  ...

[PIVOT] Recherche de clés SSH mal protégées...
Clés SSH trouvées: 2

[PIVOT] Analyse des binaires SUID/SGID...
Binaires SUID/SGID trouvés: 15

[OFFENSIVE] Simulation de Sniffing ARP
Cette simulation teste la détection des hôtes réseau.
Aucun trafic malveillant ne sera généré.

[ARP SNIFF] Collecte des informations réseau...
[ARP SNIFF] Analyse de la table ARP locale...
Hôtes détectés: 1

[ARP SNIFF] Simulation de scan ARP...
  ✓ 169.254.0.22 est actif

✓ Rapport ARP sauvegardé: /tmp/arp_sniff_report.txt
✓ Rapport de pivot sauvegardé: /tmp/pivot_report.txt
```

---

## Fichiers de Sortie

Après chaque exécution, consultez :

```bash
# Logs d'exécution
cat /home/ubuntu/framework_redblue/logs/audit_*.log

# Rapports
cat /home/ubuntu/framework_redblue/reports/report_*.md

# Sauvegardes (en cas de besoin de restauration)
ls -la /home/ubuntu/framework_redblue/backups/

# Scores temporaires
cat /tmp/score_initial.txt
cat /tmp/score_final.txt

# Rapports d'attaque
cat /tmp/pivot_report.txt
cat /tmp/arp_sniff_report.txt
```

---

## Restauration en Cas de Problème

Si quelque chose s'est mal passé après le hardening :

```bash
# 1. Identifier la sauvegarde
ls -la /home/ubuntu/framework_redblue/backups/

# 2. Restaurer les fichiers
sudo cp /home/ubuntu/framework_redblue/backups/backup_YYYYMMDD_HHMMSS/sshd_config /etc/ssh/
sudo cp /home/ubuntu/framework_redblue/backups/backup_YYYYMMDD_HHMMSS/sysctl.conf /etc/
sudo cp /home/ubuntu/framework_redblue/backups/backup_YYYYMMDD_HHMMSS/common-password /etc/pam.d/

# 3. Redémarrer les services
sudo systemctl restart ssh
sudo sysctl -p
```

---

## Aide et Support

### Afficher l'aide générale

```bash
./framework.sh --help
```

### Consulter la documentation complète

```bash
cat README.md
```

### Vérifier les logs pour les erreurs

```bash
tail -f /home/ubuntu/framework_redblue/logs/audit_*.log
```

### Tester l'installation

```bash
sudo ./install.sh
```

---

## Workflow Recommandé

### Jour 1 : Évaluation

```bash
# 1. Audit initial
sudo ./framework.sh --mode scan

# 2. Consulter le rapport
cat /home/ubuntu/framework_redblue/logs/audit_*.log

# 3. Simuler les modifications
sudo ./framework.sh --mode hardening --dry-run
```

### Jour 2 : Hardening

```bash
# 1. Appliquer les correctifs
sudo ./framework.sh --mode hardening

# 2. Tester les services
sudo systemctl status ssh
sudo sysctl -p

# 3. Consulter le rapport
cat /home/ubuntu/framework_redblue/reports/report_*.md
```

### Jour 3 : Validation

```bash
# 1. Simulation d'attaque
sudo ./framework.sh --mode offensive

# 2. Analyser les résultats
cat /tmp/pivot_report.txt
cat /tmp/arp_sniff_report.txt

# 3. Cycle complet de validation
sudo ./framework.sh --mode full
```

---

## Conseils de Sécurité

✓ **Toujours utiliser `--dry-run` avant d'appliquer le hardening**

✓ **Conserver les sauvegardes dans un endroit sûr**

✓ **Tester les services après chaque modification**

✓ **Exécuter des audits réguliers (mensuels)**

✓ **Documenter toutes les modifications apportées**

✓ **Protéger l'accès au framework (permissions restrictives)**

---

## Dépannage Rapide

| Problème | Solution |
|----------|----------|
| "Ce script doit être exécuté en tant que root" | Utiliser `sudo` |
| "Module non trouvé" | Vérifier les permissions : `chmod +x modules/*/*.sh` |
| "Erreur de configuration SSH" | Restaurer depuis les sauvegardes |
| "Sysctl ne se recharge pas" | Vérifier la syntaxe : `sudo sysctl -p` |
| "Logs vides" | Vérifier les permissions : `ls -la logs/` |

---

**Bon audit et bon hardening! 🔒**
