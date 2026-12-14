#!/bin/bash
# Lance le déploiement complet en détectant les adresses IP (aucun fichier à modifier).
#   - IP du NAS            : détectée (ou NAS_IP=... ./scripts/deploy.sh)
#   - IP du poste autorisé : celle de la session SSH (ou CLIENT_IP=... ./scripts/deploy.sh)
set -euo pipefail
cd "$(dirname "$0")/.."

NAS_IP="${NAS_IP:-$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' || true)}"
CLIENT_IP="${CLIENT_IP:-${SSH_CLIENT:-}}"; CLIENT_IP="${CLIENT_IP%% *}"
[ -n "$CLIENT_IP" ] || read -rp "IP du poste de démonstration autorisé : " CLIENT_IP
[ -n "$NAS_IP" ]    || read -rp "IP de ce NAS : " NAS_IP

echo "NAS (trusted_domains)         : $NAS_IP"
echo "Poste autorisé (port 8080)    : $CLIENT_IP"
read -rp "Continuer ? [o/N] " ans
[ "$ans" = "o" ] || { echo "Annulé."; exit 1; }

ansible-playbook site.yml --ask-vault-pass -e "nas_ip=$NAS_IP" -e "demo_client_ip=$CLIENT_IP" "$@"
