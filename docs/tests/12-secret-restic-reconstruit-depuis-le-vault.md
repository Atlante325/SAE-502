# Test 12 : le secret Restic se reconstruit depuis le vault

- **Objectif** : prouver que la suppression du fichier `/etc/nas/restic-password` n'empêche pas d'ouvrir le dépôt de sauvegarde : le mot de passe est recréé par Ansible depuis le vault.
- **Date** : 14 décembre 2026 (≈ 09:17)

## Déroulement

```bash
sudo rm /etc/nas/restic-password
sudo ls /etc/nas/
./scripts/deploy.sh --tags backup
sudo ls -l --time-style=full-iso /etc/nas/restic-password
cd /opt/nas && sudo docker compose --profile backup run --rm restic snapshots
```

## Résultat : validé

| Contrôle | Constaté |
|---|---|
| Date du fichier recréé | `2026-12-14 09:17:39`, alors que `date` affichait `09:19:31` : recréé deux minutes plus tôt |
| Droits du fichier | `-rw------- root root` |
| `PLAY RECAP` | `ok=12 changed=1 failed=0 skipped=1` |
| Tâche `Mot de passe du dépôt Restic` | `changed` : c'est le seul changement |
| Tâche `Initialisation du dépôt Restic` | `skipping` : le dépôt existant a été ouvert avec le mot de passe recréé |
| Scripts de sauvegarde, restauration, vérification | `ok` (non modifiés) : le script de restauration installé est identique au modèle corrigé (`--no-lock`) |
| `restic snapshots` | `repository 675dcf4c opened`, snapshots `9c3acd94`, `c7dab70a`, `50dd7a35` : **identiques à ceux d'avant le test** |

## Problèmes rencontrés

| # | Problème | Explication | Solution |
|---|---|---|---|
| 1 | Une première sortie `snapshots` identique à l'état d'avant a été collée sans que la suppression du fichier soit prouvée | Elle ne prouvait que l'ouverture du dépôt | Contrôle de la date du fichier (`ls -l --time-style=full-iso`) |
| 2 | Le script a demandé l'adresse du poste | Lancé en `root` : `SSH_CLIENT` absente | Saisie de l'adresse du poste ; en SSH sous `sae502`, elle est détectée |
| 3 | Les adresses avaient encore changé (`10.24.111.85` et `10.24.111.107`) | Nouveau réseau ; seul le rôle `backup` a été relancé | Le pare-feu et les domaines Nextcloud ne sont pas mis à jour : relancer `./scripts/deploy.sh --tags security,nextcloud` |

## Condition de validité

Le test ne tient que si le **mot de passe du vault** est conservé hors de la VM. Sans lui, ni le déploiement ni la restauration ne sont possibles après une reconstruction.
