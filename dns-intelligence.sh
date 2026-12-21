#!/data/data/com.termux/files/usr/bin/bash
# GNU MODDER DNS Intelligence v2.0
# Authorized, low-impact DNS reconnaissance only.

set -u

VERSION="2.0.0"
APP="GNU MODDER DNS Intelligence"
OUT_DIR="${OUT_DIR:-reports}"
TIMEOUT="${DNS_TIMEOUT:-3}"
TRIES="${DNS_TRIES:-1}"

GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'
RED='\033[0;31m'; WHITE='\033[1;37m'; DIM='\033[2m'; RESET='\033[0m'

FOUND=0
CHECKED=0
ERRORS=0
CSV=""
HTML=""
ROWS=""

banner() {
  clear 2>/dev/null || true
  printf "${GREEN}"
  cat <<'EOF'
   ██████╗ ███╗   ███╗██╗   ██╗
  ██╔════╝ ████╗ ████║██║   ██║
  ██║  ███╗██╔████╔██║██║   ██║
  ██║   ██║██║╚██╔╝██║╚██╗ ██╔╝
   ██████╔╝██║ ╚═╝ ██║ ╚████╔╝
   ╚═════╝ ╚═╝     ╚═╝  ╚═══╝
EOF
  printf "${RESET}"
  printf "${CYAN}       MODDER DNS INTELLIGENCE${RESET}\n"
  printf "${WHITE}             Version ${VERSION}${RESET}\n"
  printf '%s\n\n' '======================================================'
}

usage() {
  cat <<EOF
Usage:
  $0 example.com
  $0 -h

Environment:
  DNS_TIMEOUT=3  DNS query timeout in seconds
  DNS_TRIES=1    DNS retry count
  OUT_DIR=reports Report directory
EOF
}

need_tools() {
  local missing=()
  command -v dig >/dev/null 2>&1 || missing+=("dnsutils")
  command -v awk >/dev/null 2>&1 || missing+=("awk")
  command -v date >/dev/null 2>&1 || missing+=("coreutils")
  if ((${#missing[@]})); then
    printf "${RED}Missing dependencies: %s${RESET}\n" "${missing[*]}"
    printf "Termux: pkg install dnsutils coreutils\n"
    exit 1
  fi
}

normalize_domain() {
  local d="${1,,}"
  d="${d#http://}"; d="${d#https://}"
  d="${d%%/*}"; d="${d%%:*}"
  d="${d%.}"
  if [[ "$d" == www.* ]]; then
    printf "${YELLOW}Note: removing leading www. Use the apex domain for candidate enumeration.${RESET}\n" >&2
    d="${d#www.}"
  fi
  printf '%s' "$d"
}

valid_domain() {
  local d="$1"
  [[ ${#d} -le 253 && "$d" =~ ^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$ ]]
}

dns_status() {
  local host="$1" type="$2"
  dig +time="$TIMEOUT" +tries="$TRIES" +noall +comments "$host" "$type" 2>/dev/null |
    awk -F'status: |,' '/status:/ {print $2; exit}'
}

dns_short() {
  local host="$1" type="$2"
  dig +time="$TIMEOUT" +tries="$TRIES" +short "$type" "$host" 2>/dev/null |
    sed '/^[[:space:]]*$/d' | paste -sd ' ' -
}

csv_quote() {
  local s="${1//\"/\"\"}"
  printf '"%s"' "$s"
}

html_escape() {
  local s="$1"
  s="${s//&/\&amp;}"; s="${s//</\&lt;}"; s="${s//>/\&gt;}"; s="${s//\"/\&quot;}"
  printf '%s' "$s"
}

write_csv_row() {
  local first=1 v
  for v in "$@"; do
    (( first )) || printf ',' >> "$CSV"
    csv_quote "$v" >> "$CSV"
    first=0
  done
  printf '\n' >> "$CSV"
}

record_row() {
  local host="$1" status="$2" a="$3" aaaa="$4" cname="$5" ns="$6"
  write_csv_row "$host" "$status" "$a" "$aaaa" "$cname" "$ns"
  cat >> "$ROWS" <<EOF
<tr>
<td>$(html_escape "$host")</td><td>$(html_escape "$status")</td>
<td>$(html_escape "$a")</td><td>$(html_escape "$aaaa")</td>
<td>$(html_escape "$cname")</td><td>$(html_escape "$ns")</td>
</tr>
EOF
}

scan_host() {
  local host="$1" status a aaaa cname ns
  status="$(dns_status "$host" A)"
  status="${status:-TIMEOUT}"
  a="$(dns_short "$host" A)"; a="${a:-—}"
  aaaa="$(dns_short "$host" AAAA)"; aaaa="${aaaa:-—}"
  cname="$(dns_short "$host" CNAME)"; cname="${cname:-—}"
  ns="$(dns_short "$host" NS)"; ns="${ns:-—}"

  ((CHECKED++))
  if [[ "$status" == "NOERROR" && ( "$a" != "—" || "$aaaa" != "—" || "$cname" != "—" ) ]]; then
    ((FOUND++))
    printf "${GREEN}[+]${RESET} %-34s ${GREEN}%s${RESET}\n" "$host" "$status"
  elif [[ "$status" == "NXDOMAIN" ]]; then
    printf "${RED}[-]${RESET} %-34s %s\n" "$host" "$status"
  elif [[ "$status" == "NOERROR" ]]; then
    printf "${YELLOW}[~]${RESET} %-34s NOERROR (no queried address/CNAME)\n" "$host"
  else
    ((ERRORS++))
    printf "${YELLOW}[?]${RESET} %-34s %s\n" "$host" "$status"
  fi
  record_row "$host" "$status" "$a" "$aaaa" "$cname" "$ns"
}

write_html_report() {
  local domain="$1" stamp="$2"
  cat > "$HTML" <<EOF
<!doctype html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${APP} — Report</title>
<style>
:root{color-scheme:dark}*{box-sizing:border-box}
body{margin:0;padding:24px;background:#0b1018;color:#e8eef7;font:14px/1.5 system-ui,Arial}
main{max-width:1200px;margin:auto}h1{color:#00e59b;margin-bottom:4px}
.muted{color:#91a0b5}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:12px;margin:22px 0}
.card{background:#151f2c;border:1px solid #29384b;border-radius:12px;padding:16px}
.big{font-size:26px;font-weight:700;color:#00e59b}
.tablewrap{overflow-x:auto;background:#151f2c;border:1px solid #29384b;border-radius:12px}
table{width:100%;border-collapse:collapse;min-width:800px}th,td{text-align:left;padding:12px;border-bottom:1px solid #29384b;overflow-wrap:anywhere}
th{color:#00e59b}tr:last-child td{border-bottom:0}
footer{margin-top:24px;color:#91a0b5;font-size:12px}
</style></head><body><main>
<h1>GNU MODDER</h1><div class="muted">DNS Intelligence v${VERSION} · Authorized DNS queries</div>
<div class="grid">
<div class="card"><div class="muted">Target</div><b>$(html_escape "$domain")</b></div>
<div class="card"><div class="muted">Candidates checked</div><div class="big">${CHECKED}</div></div>
<div class="card"><div class="muted">With address/CNAME data</div><div class="big">${FOUND}</div></div>
<div class="card"><div class="muted">Errors/timeouts</div><div class="big">${ERRORS}</div></div>
</div>
<p class="muted">Generated: $(date) · Results reflect DNS responses at query time.</p>
<div class="tablewrap"><table><thead><tr><th>Hostname</th><th>Status</th><th>A</th><th>AAAA</th><th>CNAME</th><th>NS</th></tr></thead>
<tbody>
EOF
  cat "$ROWS" >> "$HTML"
  cat >> "$HTML" <<'EOF'
</tbody></table></div>
<footer>GNU MODDER DNS Intelligence · Public DNS data only. A DNS response is not proof of service availability or vulnerability.</footer>
</main></body></html>
EOF
}

scan_base_records() {
  local domain="$1" type name value
  printf "\n${CYAN}BASE DOMAIN RECORDS${RESET}\n"
  printf '%s\n' '------------------------------------------------------'
  for type in A AAAA MX NS TXT CAA DNSKEY SOA; do
    name="$domain"
    case "$type" in
      TXT) ;;
      *) ;;
    esac
    value="$(dns_short "$name" "$type")"
    [[ -n "$value" ]] || value="—"
    printf "${WHITE}%-8s${RESET} %s\n" "$type" "$value"
  done

  printf "${WHITE}%-8s${RESET} %s\n" "DMARC" "$(dns_short "_dmarc.$domain" TXT | sed 's/^$/—/')"
  printf "${WHITE}%-8s${RESET} %s\n" "SPF" "$(dns_short "$domain" TXT | grep -o 'v=spf1[^"]*' | paste -sd ' ' - | sed 's/^$/Not found/')"
}

main() {
  banner
  need_tools

  if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then usage; exit 0; fi

  local input="${1:-}"
  if [[ -z "$input" ]]; then read -rp "Target apex domain: " input; fi
  local domain
  domain="$(normalize_domain "$input")"
  if ! valid_domain "$domain"; then
    printf "${RED}Invalid domain. Example: example.com${RESET}\n"
    exit 1
  fi

  printf "\nTarget: ${CYAN}%s${RESET}\n" "$domain"
  printf "${YELLOW}Only continue if you own this domain or have explicit permission to query it.${RESET}\n"
  read -rp "Type YES to confirm authorization: " auth
  [[ "$auth" == "YES" ]] || { echo "Cancelled."; exit 0; }

  mkdir -p "$OUT_DIR"
  local stamp
  stamp="$(date +%Y%m%d_%H%M%S)"
  CSV="$OUT_DIR/dns_${domain}_${stamp}.csv"
  HTML="$OUT_DIR/dns_${domain}_${stamp}.html"
  ROWS="$OUT_DIR/.rows_${stamp}.tmp"
  trap 'rm -f "${ROWS:-}"' EXIT

  printf '"Hostname","Status","A","AAAA","CNAME","NS"\n' > "$CSV"
  : > "$ROWS"

  scan_base_records "$domain"

  printf "\n${CYAN}CANDIDATE HOSTNAME CHECKS${RESET}\n"
  printf '%s\n' '------------------------------------------------------'
  local sub
  while IFS= read -r sub; do
    [[ -z "$sub" || "$sub" == \#* ]] && continue
    scan_host "${sub}.${domain}"
  done < "subdomains.txt"

  write_html_report "$domain" "$stamp"

  printf "\n${GREEN}SCAN COMPLETE${RESET}\n"
  printf 'Checked: %s | Records with address/CNAME: %s | Errors: %s\n' "$CHECKED" "$FOUND" "$ERRORS"
  printf 'CSV:  %s\nHTML: %s\n' "$CSV" "$HTML"
}

main "$@"
