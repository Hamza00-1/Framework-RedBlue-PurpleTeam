#!/bin/bash

################################################################################
# Module d'Offensive - Simulation de Sniffing ARP
# Simule la détection des hôtes sur le réseau local via ARP
################################################################################

# ============================================================================
# CONFIGURATION
# ============================================================================

ARP_REPORT_FILE="/tmp/arp_sniff_report.txt"

# ============================================================================
# FONCTIONS
# ============================================================================

# Obtenir les informations réseau
get_network_info() {
    echo -e "\n${CYAN}[ARP SNIFF] Collecte des informations réseau...${NC}\n"
    
    echo "=== Informations Réseau ===" > "${ARP_REPORT_FILE}"
    echo "Date: $(date)" >> "${ARP_REPORT_FILE}"
    echo "" >> "${ARP_REPORT_FILE}"
    
    # Obtenir les interfaces réseau
    echo "Interfaces réseau:" >> "${ARP_REPORT_FILE}"
    ip link show >> "${ARP_REPORT_FILE}" 2>/dev/null || ifconfig >> "${ARP_REPORT_FILE}" 2>/dev/null
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "Configuration IP:" >> "${ARP_REPORT_FILE}"
    ip addr show >> "${ARP_REPORT_FILE}" 2>/dev/null || ifconfig >> "${ARP_REPORT_FILE}" 2>/dev/null
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "Table de routage:" >> "${ARP_REPORT_FILE}"
    ip route show >> "${ARP_REPORT_FILE}" 2>/dev/null || route -n >> "${ARP_REPORT_FILE}" 2>/dev/null
    
    cat "${ARP_REPORT_FILE}"
}

# Analyser la table ARP locale
analyze_arp_table() {
    echo -e "\n${CYAN}[ARP SNIFF] Analyse de la table ARP locale...${NC}\n"
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "=== Table ARP Locale ===" >> "${ARP_REPORT_FILE}"
    echo "Hôtes détectés sur le réseau:" >> "${ARP_REPORT_FILE}"
    
    # Afficher la table ARP
    if command -v arp &> /dev/null; then
        arp -a >> "${ARP_REPORT_FILE}" 2>/dev/null
        arp -a
    elif command -v ip &> /dev/null; then
        ip neigh show >> "${ARP_REPORT_FILE}" 2>/dev/null
        ip neigh show
    fi
    
    # Compter les hôtes
    local host_count=$(arp -a 2>/dev/null | grep -c "at " || ip neigh show 2>/dev/null | grep -c "REACHABLE\|STALE" || echo "0")
    echo -e "\n${YELLOW}Hôtes détectés: ${host_count}${NC}"
    echo "Hôtes détectés: ${host_count}" >> "${ARP_REPORT_FILE}"
}

# Simuler un scan ARP (sans tcpdump si non disponible)
simulate_arp_scan() {
    echo -e "\n${CYAN}[ARP SNIFF] Simulation de scan ARP...${NC}\n"
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "=== Simulation de Scan ARP ===" >> "${ARP_REPORT_FILE}"
    
    # Obtenir l'adresse IP locale et le masque réseau
    local local_ip=$(hostname -I | awk '{print $1}')
    local network_prefix=$(echo "${local_ip}" | cut -d'.' -f1-3)
    
    if [[ -z "${local_ip}" ]]; then
        echo -e "  ${RED}✗${NC} Impossible de déterminer l'adresse IP locale"
        echo "Impossible de déterminer l'adresse IP locale" >> "${ARP_REPORT_FILE}"
        return 1
    fi
    
    echo "Adresse IP locale: ${local_ip}" >> "${ARP_REPORT_FILE}"
    echo "Réseau cible: ${network_prefix}.0/24" >> "${ARP_REPORT_FILE}"
    echo "" >> "${ARP_REPORT_FILE}"
    
    # Vérifier si arp-scan est disponible
    if command -v arp-scan &> /dev/null; then
        echo -e "  ${CYAN}Utilisation de arp-scan...${NC}"
        echo "Scan ARP avec arp-scan:" >> "${ARP_REPORT_FILE}"
        arp-scan -l >> "${ARP_REPORT_FILE}" 2>/dev/null || echo "Erreur lors du scan" >> "${ARP_REPORT_FILE}"
    else
        echo -e "  ${YELLOW}arp-scan non disponible, utilisation de ping...${NC}"
        echo "Scan ARP avec ping (ICMP):" >> "${ARP_REPORT_FILE}"
        echo "Envoi de pings pour découvrir les hôtes..." >> "${ARP_REPORT_FILE}"
        
        # Ping les adresses du réseau (limité à 10 pour éviter le bruit)
        for i in {1..10}; do
            local target="${network_prefix}.${i}"
            if ping -c 1 -W 1 "${target}" > /dev/null 2>&1; then
                echo "  ✓ ${target} est actif" >> "${ARP_REPORT_FILE}"
                echo -e "  ${GREEN}✓${NC} ${target} est actif"
            fi
        done
    fi
    
    echo -e "${YELLOW}Scan ARP simulé${NC}"
}

# Analyser les protocoles réseau
analyze_network_protocols() {
    echo -e "\n${CYAN}[ARP SNIFF] Analyse des protocoles réseau...${NC}\n"
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "=== Protocoles Réseau ===" >> "${ARP_REPORT_FILE}"
    
    # Vérifier les ports ouverts
    echo "Ports ouverts (netstat/ss):" >> "${ARP_REPORT_FILE}"
    if command -v ss &> /dev/null; then
        ss -tlnp >> "${ARP_REPORT_FILE}" 2>/dev/null || ss -tln >> "${ARP_REPORT_FILE}" 2>/dev/null
    elif command -v netstat &> /dev/null; then
        netstat -tlnp >> "${ARP_REPORT_FILE}" 2>/dev/null || netstat -tln >> "${ARP_REPORT_FILE}" 2>/dev/null
    fi
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "Services réseau actifs:" >> "${ARP_REPORT_FILE}"
    ps aux | grep -E "apache|nginx|mysql|postgres|ssh" | grep -v grep >> "${ARP_REPORT_FILE}"
}

# Détecter les VLAN (si applicable)
detect_vlans() {
    echo -e "\n${CYAN}[ARP SNIFF] Détection des VLANs...${NC}\n"
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "=== Détection des VLANs ===" >> "${ARP_REPORT_FILE}"
    
    # Vérifier les interfaces VLAN
    if ip link show | grep -q "@"; then
        echo "VLANs détectés:" >> "${ARP_REPORT_FILE}"
        ip link show | grep "@" >> "${ARP_REPORT_FILE}"
    else
        echo "Aucun VLAN détecté" >> "${ARP_REPORT_FILE}"
    fi
}

# Analyser le trafic réseau (statistiques)
analyze_traffic_stats() {
    echo -e "\n${CYAN}[ARP SNIFF] Analyse des statistiques de trafic...${NC}\n"
    
    echo "" >> "${ARP_REPORT_FILE}"
    echo "=== Statistiques de Trafic ===" >> "${ARP_REPORT_FILE}"
    
    # Obtenir les statistiques d'interface
    if command -v ip &> /dev/null; then
        echo "Statistiques d'interface:" >> "${ARP_REPORT_FILE}"
        ip -s link >> "${ARP_REPORT_FILE}" 2>/dev/null
    fi
    
    # Obtenir les statistiques TCP/IP
    echo "" >> "${ARP_REPORT_FILE}"
    echo "Statistiques TCP/IP:" >> "${ARP_REPORT_FILE}"
    netstat -s >> "${ARP_REPORT_FILE}" 2>/dev/null || ss -s >> "${ARP_REPORT_FILE}" 2>/dev/null
}

# ============================================================================
# MAIN OFFENSIVE
# ============================================================================

main_offensive() {
    echo -e "\n${CYAN}[OFFENSIVE] Simulation de Sniffing ARP${NC}\n"
    
    echo -e "${YELLOW}Cette simulation teste la détection des hôtes réseau.${NC}"
    echo -e "${YELLOW}Aucun trafic malveillant ne sera généré.${NC}\n"
    
    # Exécuter les analyses
    get_network_info
    analyze_arp_table
    simulate_arp_scan
    analyze_network_protocols
    detect_vlans
    analyze_traffic_stats
    
    # Afficher le rapport
    echo -e "\n${GREEN}✓${NC} Rapport ARP sauvegardé: ${ARP_REPORT_FILE}"
    
    return 0
}

# Exporter la fonction pour le framework
export -f main_offensive
