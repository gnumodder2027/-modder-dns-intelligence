🦊 GNU MODDER — DNS Intelligence

<h3 align="center">PASSIVE DNS RECONNAISSANCE TOOL</h3><p align="center">
  <img src="../logo.png" width="180" alt="GNU MODDER"/>
</p><p align="center">
  <b>Discover. Analyze. Understand.</b>
</p><p align="center">
  <img src="https://img.shields.io/badge/PROJECT-GNU%20MODDER-00e600?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/VERSION-2.0.0-blue?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/PLATFORM-LINUX%20%7C%20TERMUX-black?style=for-the-badge"/>
  <img src="https://img.shields.io/badge/LICENSE-MIT-green?style=for-the-badge"/>
</p>---

🚀 About

GNU MODDER DNS Intelligence is a lightweight DNS reconnaissance tool developed by GNU MODDER for Linux and Termux environments.

Designed for security researchers, developers and cybersecurity enthusiasts, this tool automates the collection and analysis of publicly available DNS information.

With a simple terminal interface, DNS Intelligence helps identify DNS records, inspect domain configurations and verify candidate hostnames through standard DNS queries.

The project focuses on simplicity, efficiency and responsible security research.

⚡ Features

Feature| Description
🔎 DNS Enumeration| Checks candidate hostnames
🌐 IPv4 Discovery| Retrieves A records
🌍 IPv6 Discovery| Retrieves AAAA records
🔗 CNAME Analysis| Identifies DNS aliases
🖥️ Nameserver Lookup| Retrieves NS records
📧 MX Inspection| Identifies mail exchangers
🛡️ SPF Analysis| Inspects SPF TXT policies
🔐 DMARC Inspection| Retrieves DMARC configuration
📜 DNSSEC| Queries DNSKEY records
🏛️ CAA Lookup| Checks certificate authority records
📊 CSV Export| Generates structured results
📄 HTML Reporting| Creates visual HTML reports

🖥️ Interface

GNU MODDER DNS Intelligence provides a command-line interface with:

- GNU MODDER branding.
- Colored DNS status indicators.
- Hostname-by-hostname results.
- DNS record information.
- Scan statistics.
- Automatic report generation.

🧰 Requirements

- Linux or Android with Termux.
- Bash.
- DNS utilities ("dig").
- Standard Unix command-line utilities.

📥 Installation

Termux

pkg update && pkg upgrade -y
pkg install bash dnsutils coreutils git -y

Clone the repository

git clone https://github.com/gnumodder2027/gnu-modder-dns-intelligence.git

cd gnu-modder-dns-intelligence

Set execution permissions

chmod +x dns-intelligence.sh

▶️ Usage

Run the tool:

./dns-intelligence.sh example.com

You can also provide a domain with a URL or "www" prefix. The script normalizes the input to its apex domain.

Before execution, the tool requests confirmation that you are authorized to assess the domain.

Important: Only continue with domains you own or have explicit permission to assess.

📂 Project Structure

gnu-modder-dns-intelligence/
│
├── dns-intelligence.sh
├── subdomains.txt
├── README.md
├── LICENSE
│
└── reports/
    ├── dns_example.com_TIMESTAMP.csv
    └── dns_example.com_TIMESTAMP.html

📊 Reporting System

Each analysis generates two reports.

CSV Report

Structured DNS results suitable for spreadsheets and further analysis.

HTML Report

A self-contained report featuring:

- Target domain.
- Number of candidates checked.
- Records with address or CNAME data.
- Errors and timeouts.
- Detailed DNS results.

⚙️ Configuration

Customize candidate hostnames

Edit:

nano subdomains.txt

Add or remove candidate labels:

www
mail
portal
api
vpn
dev
staging

The tool checks these labels against the selected domain.

Adjust DNS timeout

DNS_TIMEOUT=5 DNS_TRIES=1 ./dns-intelligence.sh example.com

Change report directory

OUT_DIR=my-reports ./dns-intelligence.sh example.com

🛠️ Technology Stack

<p align="center">
  <img src="https://skillicons.dev/icons?i=bash,linux,git,github"/>
</p>- Bash Scripting
- DNS / DIG
- Linux
- Termux
- HTML5
- CSV

🔒 Responsible Use

GNU MODDER DNS Intelligence is designed for passive DNS information gathering.

It performs standard DNS queries and does not perform:

- Port scanning.
- Vulnerability exploitation.
- Authentication attempts.
- Unauthorized system access.
- Service disruption.

DNS responses are informational and do not establish that a service is accessible or vulnerable.

Always obtain authorization before assessing domains that you do not own.

🧑‍💻 Developed By

<p align="center">
  <b>GNU MODDER</b><br/>
  GNU23 DIGITAL LABS
</p>Independent Technology & Development Initiative.

Focused on:

- Artificial Intelligence.
- Cybersecurity.
- Software Development.
- Open Source.
- Automation.

⭐ Support the Project

If you find GNU MODDER DNS Intelligence useful:

- ⭐ Star the repository.
- 🍴 Fork the project.
- 🐛 Report bugs.
- 💡 Suggest improvements.
- 🤝 Contribute to development.

Every contribution helps the project grow.

---

<p align="center">
  <b>GNU MODDER — Beyond the Code.</b>
</p><p align="center">
  <i>Building technology. Exploring possibilities. Creating the future.</i>
</p><p align="center">
  © 2026 GNU MODDER · GNU23 DIGITAL LABS
</p>
