# Test 09 : contenu d'une sauvegarde (fichiers, configuration, dump)

- **Objectif** : prouver qu'un snapshot Restic contient les données utilisateur, la configuration Nextcloud et le dump PostgreSQL, pris de façon cohérente.
- **Date** : 3 décembre 2026
- **Commandes** :
  ```bash
  sudo /usr/local/sbin/nas-backup.sh
  cd /opt/nas && sudo docker compose --profile backup run --rm restic ls latest --long | grep -E "empreinte|config.php|nextcloud.sql"
  ```

## Résultat : validé

Snapshot `9c3acd94` (2026-12-03 07:03:42 UTC, hôte `nas`, tag `nextcloud`, 74,419 Mio). Chemins : `/data/nextcloud/html/data`, `/data/nextcloud/html/config`, `/data/nextcloud/html/custom_apps`, `/data/nextcloud/html/themes`, `/data/backup-staging/nextcloud.sql`.

| Élément | Constaté |
|---|---|
| Dump PostgreSQL | `/data/backup-staging/nextcloud.sql`, 965 134 octets |
| Configuration | `config.php` (1 775 octets, `-rw-r-----`), `redis.config.php`, `autoconfig.php`, etc. |
| Fichier utilisateur | `/data/nextcloud/html/data/admin/files/empreinte fichier.txt`, 86 octets (propriétaire 33 = `www-data`) |

## Problèmes rencontrés

| # | Problème | Cause | Solution |
|---|---|---|---|
| 1 | Le premier `grep` ne trouvait pas `test-restauration` dans le snapshot | Le fichier envoyé dans Nextcloud s'appelait `empreinte fichier.txt`, pas `test-restauration.txt` | Recherche avec `grep -i empreinte` |
| 2 | Le nom contenait une **espace** | WebDAV encode l'espace (`%20`) et le script de vérification ne retrouvait pas le nom | Fichier renommé `empreinte-fichier.txt` |
| 3 | Deux empreintes différentes (`1efdab4f...f712` et `5cfe322c...ca5e`) | Ce sont les empreintes de **deux fichiers différents** : `test-restauration.txt` sur le PC (34 octets, avec retour à la ligne Windows ; empreinte recalculée à l'identique) et `empreinte-fichier.txt` sur le serveur (86 octets) | Empreinte de référence prise **sur le serveur** : `sha256sum /srv/nas/data/nextcloud/html/data/admin/files/empreinte-fichier.txt` |
| 4 | Erreur PowerShell « chemin d'accès introuvable » | `Get-FileHash` avait été lancé avant `Set-Content` (copier-coller de deux lignes dans le mauvais ordre) | Commandes lancées l'une après l'autre |
| 5 | `/opt/nas && sudo docker compose ...` → « Is a directory » | `cd` manquant devant `/opt/nas` | `cd /opt/nas && sudo docker compose ...` |

## Remarque

La cohérence vient du **mode maintenance** de Nextcloud activé pendant le dump et la copie, et désactivé automatiquement en fin de script (même en cas d'erreur, par `trap`).
