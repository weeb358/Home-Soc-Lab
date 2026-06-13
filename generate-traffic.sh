#!/bin/bash

# ============================================
# SOC ELK Lab - Attack Simulation Script
# Generates realistic security events for testing
# ============================================

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}[+] Starting attack simulation...${NC}"

# 1. SSH Brute Force Simulation
echo -e "${YELLOW}[1/8] Simulating SSH brute force...${NC}"
for i in {1..10}; do
    ssh invaliduser@localhost -o ConnectTimeout=1 2>&1 &
done
sleep 2

# 2. Port Scanning
echo -e "${YELLOW}[2/8] Running port scan...${NC}"
sudo nmap -sS -p 1-1000 localhost > /dev/null 2>&1

# 3. Web Attack Simulation
echo -e "${YELLOW}[3/8] Simulating SQL injection...${NC}"
curl -s "http://localhost/test?id=1' OR '1'='1" > /dev/null 2>&1
curl -s "http://localhost/test?cmd=;cat /etc/passwd" > /dev/null 2>&1

# 4. XSS Attempt
echo -e "${YELLOW}[4/8] Simulating XSS attack...${NC}"
curl -s "http://localhost/search?q=<script>alert('XSS')</script>" > /dev/null 2>&1

# 5. Directory Traversal
echo -e "${YELLOW}[5/8] Simulating directory traversal...${NC}"
curl -s "http://localhost/../../../etc/passwd" > /dev/null 2>&1

# 6. Metasploit Port Connection
echo -e "${YELLOW}[6/8] Simulating reverse shell connection...${NC}"
nc -zv localhost 4444 2>&1 &
nc -zv localhost 3389 2>&1 &

# 7. DNS Tunneling Simulation
echo -e "${YELLOW}[7/8] Simulating DNS queries...${NC}"
for i in {1..5}; do
    nslookup google.com > /dev/null 2>&1
    dig A test.malicious-domain.com > /dev/null 2>&1
done

# 8. Sudo Command Generation
echo -e "${YELLOW}[8/8] Generating audit logs...${NC}"
sudo ls /root > /dev/null 2>&1
sudo cat /etc/shadow > /dev/null 2>&1

echo -e "\n${GREEN}[+] Attack simulation complete!${NC}"
echo -e "${YELLOW}Check Kibana at http://localhost:5601${NC}"
echo -e ""
echo -e "Expected detected events:"
echo -e "  • SSH brute force attempts"
echo -e "  • Port scanning activity"
echo -e "  • Web application attacks"
echo -e "  • Firewall drops"
echo -e "  • Privilege escalation attempts"
