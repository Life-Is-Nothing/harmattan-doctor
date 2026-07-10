#!/usr/bin/env bash
# HARMATTAN Suite Doctor — health + tools + disk
set -euo pipefail

RED='\033[0;31m';GRN='\033[0;32m';YLW='\033[1;33m';CYN='\033[0;36m';NC='\033[0m'
ok(){ echo -e "${GRN}[+]${NC} $*"; }
warn(){ echo -e "${YLW}[!]${NC} $*"; }
bad(){ echo -e "${RED}[-]${NC} $*"; }
info(){ echo -e "${CYN}[*]${NC} $*"; }

export PATH="${HOME}/.local/bin:${HOME}/go/bin:${PATH}"

echo "═══════════════════════════════════════"
echo "  HARMATTAN Suite Doctor"
echo "═══════════════════════════════════════"
echo

# Services
declare -A PORTS=(
  [Hub]=8077
  [Network]=8088
  [PT]=8090
  [Sahel]=8099
  [Cortex]=8100
)
info "Services (HTTP local)"
for name in Hub Network PT Sahel Cortex; do
  port=${PORTS[$name]}
  if curl -sS -o /dev/null -m 2 --connect-timeout 1 "http://127.0.0.1:${port}/" 2>/dev/null \
     || curl -sS -o /dev/null -m 2 --connect-timeout 1 "http://127.0.0.1:${port}/api/health" 2>/dev/null; then
    ok "$name :$port UP"
  else
    # try TCP only
    if timeout 1 bash -c "echo >/dev/tcp/127.0.0.1/$port" 2>/dev/null; then
      warn "$name :$port port open (HTTP not confirmed)"
    else
      bad "$name :$port DOWN"
    fi
  fi
done
echo

info "Outils recon / PT"
TOOLS=(nmap masscan nuclei subfinder httpx ffuf gobuster whatweb curl jq hydra dig)
ready=0
for t in "${TOOLS[@]}"; do
  if command -v "$t" &>/dev/null; then
    ok "$t → $(command -v "$t")"
    ready=$((ready+1))
  else
    bad "$t manquant"
  fi
done
echo "  → $ready/${#TOOLS[@]} outils présents"
echo

info "Disque"
df -h "$HOME" 2>/dev/null | tail -1 || df -h / | tail -1
echo

info "Projets HARMATTAN (home)"
for d in harmattan harmattan-pt harmattan-hub harmattan-cortex sahel-shield WAR-MACHINE; do
  p="${HOME}/${d}"
  if [[ -d "$p" ]]; then
    ok "$d"
  else
    warn "$d absent"
  fi
done
echo

info "Python"
python3 --version 2>/dev/null || bad "python3 manquant"
echo

info "GitHub CLI"
if command -v gh &>/dev/null; then
  ok "gh $(gh --version | head -1)"
  gh auth status 2>&1 | head -3 || true
else
  warn "gh non installé"
fi
echo
ok "Doctor terminé"
