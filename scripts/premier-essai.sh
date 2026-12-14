#!/bin/bash
# Premier essai sur une VM DE LABORATOIRE sans données à conserver.
# Portée : inventaire, rôles common, docker, storage (pas Nextcloud ni sauvegarde).
# Résultats enregistrés dans docs/essai-1/ pour être joints au retour.
set -uo pipefail
cd "$(dirname "$0")/.."
OUT=docs/essai-1
mkdir -p "$OUT"
export ANSIBLE_FORCE_COLOR=0

{
  echo "== Date =="; date -Is
  echo "== Système =="; lsb_release -ds; uname -r
  echo "== Ansible =="; ansible --version | head -n 3
  echo "== Disques vus par la VM =="; lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS
  echo "== Inventaire =="; ansible-inventory --graph
  echo "== Contrôle de syntaxe =="; ansible-playbook site.yml --syntax-check
} 2>&1 | tee "$OUT/00-preparation.log"

TAGS="common,docker,storage"
echo; echo "===== EXÉCUTION 1 (tags: $TAGS) ====="
ansible-playbook site.yml --tags "$TAGS" 2>&1 | tee "$OUT/01-execution-1.log"
echo; echo "===== EXÉCUTION 2 : preuve d'idempotence (attendu : changed=0) ====="
ansible-playbook site.yml --tags "$TAGS" 2>&1 | tee "$OUT/02-execution-2.log"

{
  echo "== Récapitulatifs =="; grep -A3 "PLAY RECAP" "$OUT/01-execution-1.log" "$OUT/02-execution-2.log"
  echo "== Docker =="; docker --version; docker compose version
  echo "== Montages =="; findmnt /srv/nas/data; findmnt /srv/nas/backup; df -h /srv/nas/data /srv/nas/backup
  echo "== fstab =="; grep -E "NAS|UUID" /etc/fstab
} 2>&1 | tee "$OUT/03-verifications.log"
