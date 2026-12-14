# Test 06 : déploiement complet (six rôles)

- **Objectif** : déployer le NAS de bout en bout : `common`, `security`, `docker`, `storage`, `nextcloud`, `backup`.
- **Date** : 3 décembre 2026
- **Commande** : `./scripts/deploy.sh` (vault chiffré, mots de passe de test)
- **Journal** : `docs/essai-1/06-deploiement-complet.log`

## Résultat final : validé

`PLAY RECAP` : `ok=87 changed=20 failed=0 skipped=7`

Conteneurs (`docker compose ps` dans `/opt/nas`) :

| Conteneur | Image | État |
|---|---|---|
| `nas-app-1` | `nextcloud:35.0.2-apache` | Up, `0.0.0.0:8080->80/tcp` |
| `nas-cron-1` | `nextcloud:35.0.2-apache` | Up |
| `nas-db-1` | `postgres:16-alpine` | Up (healthy) |
| `nas-redis-1` | `redis:7.4-alpine` | Up (healthy) |

Le conteneur `restic/restic:0.18.1` n'apparaît pas : il est lancé à la demande par la sauvegarde.

## Problèmes rencontrés

| # | Problème | Cause | Solution |
|---|---|---|---|
| 1 | `sudo: interactive authentication is required` (`Premature end of stream waiting for become success`) | Ansible ne peut pas saisir le mot de passe `sudo` ; jusque-là, les essais avaient été faits en `root` | `echo "$USER ALL=(ALL) NOPASSWD:ALL" \| sudo tee /etc/sudoers.d/90-lab` (VM de labo uniquement ; à supprimer à la fin) |
| 2 | `./scripts/deploy.sh: line 9: SSH_CLIENT: unbound variable` | Le script est en `set -u` et la variable `SSH_CLIENT` n'existe pas en `root` ni sur la console | `${SSH_CLIENT:-}` dans `scripts/deploy.sh` |
| 3 | Le script s'arrêtait en silence sans route réseau | `ip route get` en échec + `set -e` + `pipefail` | `\|\| true` ajouté à la détection de l'IP du NAS |
| 4 | Le script demandait l'adresse du poste autorisé | Lancé en `root` : la session SSH n'est pas visible | Se connecter en `sae502` en SSH depuis le PC, ou `CLIENT_IP=... ./scripts/deploy.sh` |
| 5 | Impossible d'entrer dans `/opt/nas` sans `sudo` | Dossier `0750` appartenant à `root` : il contient le `.env` avec les mots de passe | Voulu ; utiliser `sudo` |
| 6 | L'écran de connexion affichait `nas01 login:` et non `ubuntu-server` | Le rôle `common` a renommé la machine | Identifiant inchangé : `sae502` |
| 7 | Adresses IP écrites en dur dans `main.yml`, qui changent avec le réseau | Réseau changeant (`192.168.1.x`, puis `172.16.212.x`, puis `10.24.111.x`) | Détection automatique au lancement (`nas_ip`, `demo_client_ip`) et script `deploy.sh` |
| 8 | Affichage tronqué de `nextcloud_allowed_cidrs: [` par `grep` | Simple artefact d'affichage | Fichier vérifié avec `grep -n -A3` : valeur sur une seule ligne |

## Remarques

- Le groupe `docker` n'est effectif pour `sae502` qu'après reconnexion ; les commandes `docker` s'utilisent avec `sudo`.
- Les mots de passe du vault sont des mots de passe de **test**.
