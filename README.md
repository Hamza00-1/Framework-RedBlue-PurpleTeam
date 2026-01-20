# Framework RedBlue: Automated Purple Team Security Orchestrator

## Project Overview
**Framework RedBlue** is an automated, agentless security framework designed for Linux environments. It bridges the gap between offensive security (Red Team) and defensive hardening (Blue Team), providing a complete **Purple Team** workflow. The framework is specifically engineered for compatibility with legacy systems (e.g., Metasploitable 2) while maintaining modern security standards.

## Key Features
- **Agentless Orchestration**: Deploys and executes security modules over SSH without permanent installation on the target.
- **Blue Team (Audit & Detection)**:
    - **SSH Audit**: Validates secure configurations (Protocol 2, Root Login disabling).
    - **Kernel Hardening Audit**: Checks `sysctl` parameters for DoS protection and anti-spoofing.
    - **Intrusion Detection**: Real-time monitoring for backdoors and suspicious network connections.
- **Red Team (Attack Simulation)**:
    - **Reverse Shell**: Demonstrates exploitation via Named Pipes (FIFO) for legacy systems.
    - **Reconnaissance**: Automated ARP sniffing and local network mapping.
    - **Privilege Escalation**: Scans for SUID binaries and sensitive file exposures.
- **Hardening (Automated Remediation)**:
    - **Firewall Control**: Automated `iptables` rules to block data exfiltration.
    - **System Lockdown**: Neutralizes offensive tools (e.g., `chmod 000` on `nc`).
    - **Configuration Hardening**: Automated patching of SSH, PAM, and Kernel parameters.

## Architecture
The framework follows a modular structure:
- `framework.sh`: The main orchestrator.
- `modules/scan/`: Defensive audit scripts.
- `modules/offensive/`: Attack simulation scripts.
- `modules/hardening/`: Remediation and lockdown scripts.
- `logs/` & `reports/`: Automated logging and Markdown report generation.

## Security Parameters & Implementation
This project emphasizes **DevSecOps** principles by automating the security lifecycle:
1.  **Vulnerability Assessment**: Scoring system (0-100) based on configuration audits.
2.  **Exploitation Proof-of-Concept**: Proving the impact of vulnerabilities through controlled simulations.
3.  **Real-time Detection**: Identifying active threats during the exploitation phase.
4.  **Automated Hardening**: Applying immediate fixes to mitigate identified risks.

## How to Use
### Prerequisites
- A Linux environment (Kali Linux recommended for the orchestrator).
- SSH access to the target machine.

### Execution
Run the main framework with the desired mode:
```bash
# Perform a security scan
sudo ./framework.sh --mode scan

# Apply hardening patches
sudo ./framework.sh --mode hardening

# Run an offensive simulation
sudo ./framework.sh --mode offensive

# Execute the full security lifecycle
sudo ./framework.sh --mode full
```

## Author
**Hamza Khchichine**
*Cybersécurité & Scripting Avancé*
*Academic Year: 2025-2026*

---
*Note: This framework is intended for educational and authorized security testing purposes only.*
