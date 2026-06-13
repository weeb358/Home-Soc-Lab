# 🔐 HOME SOC LAB - ELK Stack Security Monitoring

![ELK Stack](https://img.shields.io/badge/ELK-Stack-005571?style=for-the-badge&logo=elastic&logoColor=white)
![Suricata](https://img.shields.io/badge/Suricata-IDS-orange?style=for-the-badge)
![Kali Linux](https://img.shields.io/badge/Kali-Linux-557C94?style=for-the-badge&logo=kali-linux&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)

## 📋 Project Overview

A comprehensive **Security Operations Center (SOC)** home lab built on Kali Linux, featuring:
- **Elasticsearch** - Centralized log storage and search engine
- **Logstash** - Log ingestion, parsing, and enrichment pipeline
- **Kibana** - Real-time dashboards, visualizations, and alerting
- **Suricata** - Network-based Intrusion Detection System (IDS)
- **Custom Detection Rules** - SSH brute force, port scans, web attacks, privilege escalation

## 🏗️ Architecture

```
┌─────────────┐     ┌─────────────┐     ┌──────────────┐
│  Kali Linux │────▶│  Logstash   │────▶│ Elasticsearch│
│  Log Sources│     │  (Parser)   │     │  (Storage)   │
└─────────────┘     └─────────────┘     └──────┬───────┘
       │                                        │
┌──────┴──────┐                          ┌──────┴───────┐
│  Suricata   │                          │   Kibana     │
│   (NIDS)    │                          │(Dashboards)  │
└─────────────┘                          └──────────────┘
```

### Log Sources
| Source | Type | Events |
|--------|------|--------|
| `/var/log/auth.log` | Authentication | SSH logins, sudo commands |
| `/var/log/syslog` | System | Service starts, errors |
| `iptables` | Firewall | Blocked connections, drops |
| Suricata | NIDS | Malware, scanning, exploits |

### Detection Capabilities
- ✅ SSH Brute Force Detection
- ✅ Port Scan Detection
- ✅ SQL Injection Attempts
- ✅ XSS Attack Detection
- ✅ Directory Traversal
- ✅ Reverse Shell Detection
- ✅ Privilege Escalation Monitoring
- ✅ Firewall Rule Violations

## 🚀 Quick Start

### Prerequisites
- Kali Linux 2024.1+ (or any Debian-based Linux)
- 8GB RAM minimum (16GB recommended)
- 20GB free disk space
- Internet connection

### One-Command Installation

```bash
git clone https://github.com/YOUR_USERNAME/home-soc-lab.git
cd home-soc-lab
chmod +x setup.sh
./setup.sh
```

**That's it!** The script installs Docker, configures everything, and starts the ELK stack.

### Access the Lab
- **Kibana Dashboard**: http://localhost:5601
- **Elasticsearch API**: http://localhost:9200

## 📊 Screenshots

### SOC Overview Dashboard
![Dashboard](screenshots/dashboard.png)

### SSH Brute Force Detection
![SSH Alerts](screenshots/ssh-alerts.png)

### Network Intrusion Alerts
![Suricata](screenshots/suricata.png)

### Attack Timeline
![Timeline](screenshots/timeline.png)

## 🔧 Usage

### Generate Test Security Events
```bash
./generate-traffic.sh
```
This simulates real-world attacks to populate your dashboards.

### Create Kibana Index Pattern
1. Navigate to **Stack Management → Index Patterns**
2. Click **Create index pattern**
3. Enter: `soc-*`
4. Select `@timestamp` as time field
5. Click **Create index pattern**

### Import Pre-built Dashboards
```bash
# Import dashboard configurations
curl -X POST "http://localhost:5601/api/saved_objects/_import" \
  -H "kbn-xsrf: true" \
  --form file=@dashboards/kibana-export.ndjson
```

## 📈 Sample Detection Rules

### SSH Brute Force (Elasticsearch Query)
```json
{
  "query": {
    "bool": {
      "must": [
        { "match": { "event.category": "authentication_failure" } }
      ],
      "filter": [
        { "range": { "@timestamp": { "gte": "now-5m" } } }
      ]
    }
  }
}
```

### Suricata Critical Alert
```json
{
  "query": {
    "bool": {
      "must": [
        { "match": { "type": "suricata" } },
        { "range": { "alert.severity": { "gte": 2 } } }
      ]
    }
  }
}
```

## 🛠️ Commands Reference

| Command | Description |
|---------|-------------|
| `sudo docker-compose up -d` | Start ELK Stack |
| `sudo docker-compose down` | Stop ELK Stack |
| `sudo docker-compose ps` | Check service status |
| `sudo docker-compose logs -f` | View live logs |
| `./generate-traffic.sh` | Generate test attacks |
| `curl localhost:9200/_cat/indices` | List Elasticsearch indices |

## 📁 Project Structure
```
home-soc-lab/
├── docker-compose.yml          # Container orchestration
├── setup.sh                    # Automated installer
├── generate-traffic.sh         # Attack simulator
├── logstash/
│   └── pipeline/
│       └── logstash.conf       # Log parsing rules
├── suricata/
│   ├── suricata.yaml           # IDS configuration
│   ├── rules/                  # Suricata rules
│   └── logs/                   # Suricata alerts
├── elasticsearch/
│   └── data/                   # Elasticsearch data
├── logs/                       # System logs (mounted)
├── dashboards/                 # Kibana dashboard exports
└── screenshots/                # Project screenshots
```

## 🎯 Learning Objectives

This project demonstrates competency in:

- **SIEM Implementation**: Deploying and configuring ELK Stack
- **Log Management**: Centralized log collection and parsing
- **Detection Engineering**: Writing rules for common attack patterns
- **Network Monitoring**: Deploying Suricata IDS
- **Incident Response**: Alert triage and investigation workflows
- **Threat Hunting**: Using Kibana for proactive threat detection

## 📝 Resume Bullet Points

Use these on your resume after completing this project:

> "Architected comprehensive security monitoring environment utilizing ELK Stack (Elasticsearch, Logstash, Kibana) for centralized log aggregation, real-time threat detection, and incident visualization"

> "Configured data pipeline ingestion from multiple sources (firewall, IDS/IPS, endpoints) enabling correlation analysis and anomaly detection across network infrastructure"

> "Developed custom Kibana dashboards and alerting rules to identify security events, reduce mean time to detection (MTTD), and streamline forensic investigation workflows"

## 🤝 Contributing

Feel free to fork this project, submit PRs, or suggest improvements!

## ⚠️ Disclaimer

This is for educational purposes only. Only deploy in isolated lab environments.

## 📜 License

MIT License - See LICENSE file

---

**⭐ Star this repo if you found it useful!**

**Built with ❤️ for aspiring SOC Analysts**
