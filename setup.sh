#!/bin/bash

# ============================================
# SOC ELK Lab - One-Command Setup
# Tested on: Kali Linux 2024.1+
# Author: SOC Analyst Portfolio Project
# ============================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}[+] Starting SOC ELK Lab Setup...${NC}"

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    echo -e "${YELLOW}[!] Please run as regular user, not root${NC}"
    exit 1
fi

# Install Docker
echo -e "${GREEN}[+] Installing Docker...${NC}"
sudo apt update -y
sudo apt install docker.io docker-compose -y
sudo systemctl enable docker --now
sudo usermod -aG docker $USER

# Set vm.max_map_count
echo -e "${GREEN}[+] Setting system parameters...${NC}"
sudo sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf

# Create directory structure
echo -e "${GREEN}[+] Creating directory structure...${NC}"
mkdir -p elasticsearch/data logstash/pipeline suricata/{logs,rules} logs pcap

# Configure log forwarding
echo -e "${GREEN}[+] Configuring log forwarding...${NC}"
sudo bash -c "cat > /etc/rsyslog.d/50-soc-forward.conf << 'EOF'
auth,authpriv.* /home/${USER}/soc-elk-lab/logs/auth.log
*.* /home/${USER}/soc-elk-lab/logs/syslog
kern.* /home/${USER}/soc-elk-lab/logs/iptables.log
EOF"

sudo systemctl restart rsyslog

# Set up iptables logging
echo -e "${GREEN}[+] Setting up iptables logging...${NC}"
sudo iptables -A INPUT -p tcp --dport 22 -m limit --limit 5/min -j LOG --log-prefix "SSH ATTEMPT: " --log-level 7
sudo iptables -A INPUT -p tcp --dport 4444 -j LOG --log-prefix "METASPLOIT: " --log-level 7
sudo iptables -A INPUT -p tcp --dport 3389 -j LOG --log-prefix "RDP ATTEMPT: " --log-level 7

# Download Suricata rules
echo -e "${GREEN}[+] Downloading Suricata rules...${NC}"
cd suricata/rules
wget -q https://rules.emergingthreats.net/open/suricata-6.0.8/emerging.rules.tar.gz
tar -xzf emerging.rules.tar.gz
cd ../..

# Start ELK Stack
echo -e "${GREEN}[+] Starting ELK Stack...${NC}"
sudo docker-compose up -d

echo -e "${GREEN}[+] Waiting for services to start (60 seconds)...${NC}"
sleep 60

# Check services
echo -e "${GREEN}[+] Checking services...${NC}"
curl -s http://localhost:9200 > /dev/null && echo -e "${GREEN}[✓] Elasticsearch is running${NC}" || echo -e "${RED}[✗] Elasticsearch failed${NC}"

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}  SOC ELK Lab Setup Complete!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e ""
echo -e "Kibana:  ${YELLOW}http://localhost:5601${NC}"
echo -e "Elastic: ${YELLOW}http://localhost:9200${NC}"
echo -e ""
echo -e "Next steps:"
echo -e "  1. Open Kibana at http://localhost:5601"
echo -e "  2. Create index pattern: ${YELLOW}soc-*${NC}"
echo -e "  3. Run: ${YELLOW}./generate-traffic.sh${NC} to simulate attacks"
echo -e ""
echo -e "${RED}IMPORTANT: Logout and login again for Docker permissions${NC}"
