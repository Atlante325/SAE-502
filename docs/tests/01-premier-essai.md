# Test 01 : premier essai (inventaire, rôles `common`, `docker`, `storage`)

- **Objectif** : vérifier que l'inventaire et les trois premiers rôles s'exécutent sur une VM de laboratoire vierge, et que le second passage ne change rien (idempotence).
- **Date** : 2 décembre 2026
- **Commande** : `./scripts/premier-essai.sh` (journaux dans `docs/essai-1/`)
- **Environnement** : VM Ubuntu Server 26.04, 3 disques VirtualBox (25 Go système, 5 Go données, 10 Go sauvegarde)

## Résultat final : validé

| Passage | `PLAY RECAP` |
|---|---|
| 1 | `ok=54 changed=11 failed=0 skipped=1` |
| 2 | `ok=48 changed=0 failed=0 skipped=6` |

| Contrôle | Constaté |
|---|---|
| Docker | 29.10.1 (build c48360f) |
| Docker Compose | v5.8.1 |
| `/srv/nas/data` | `/dev/sdb`, ext4, 4,9 Go, monté |
| `/srv/nas/backup` | `/dev/sdc`, ext4, 9,8 Go, monté |
| `/etc/fstab` | deux lignes en `UUID=` (`a632a5e4-...` données, `5c49d605-...` sauvegarde), options `defaults,noatime`, sans `nofail` |
| Labels | `NAS-DATA` sur `sdb`, `NAS-BACKUP` sur `sdc` |

## Problèmes rencontrés

| # | Problème | Cause | Solution |
|---|---|---|---|
| 1 | `apt install openssh-server` échouait (`Failed to fetch ... archive.ubuntu.com`) | La VM n'avait pas d'accès réseau | Réseau de la VM corrigé (diagnostic : `ip -br a`, `ip route`, test de connexion sans `ping`, DNS) |
| 2 | Clavier en QWERTY ; `localectl set-keymap fr` répondait « keymap is not installed » | `localectl` cherche des claviers de console que le paquet `kbd` fournit, absent d'Ubuntu Server | `sudo dpkg-reconfigure keyboard-configuration`, puis `sudo setupcon` ; sinon connexion en SSH depuis le PC |
| 3 | Confusion à la création des disques VirtualBox (fenêtre « Ajouter » demandant un fichier existant) | « Ajouter » ouvre un `.vdi` existant ; il fallait « Créer » | Création de `nas_data.vdi` (5 Go) et `nas_backup.vdi` (10 Go), alloués dynamiquement, sur le contrôleur SATA |
| 4 | Échec : `There was an issue creating /srv/nas/data ... [Errno 1] Operation not permitted` (`ok=29 changed=9 failed=1`, puis `ok=28 failed=1`) | Ansible applique l'attribut immuable (`chattr +i`) à **tous** les dossiers parents qu'il crée : `/srv/nas` est devenu immuable et `/srv/nas/data` ne pouvait plus y être créé | Tâche ajoutée dans `roles/storage/tasks/disk.yml` : le dossier parent est créé **sans** attribut. Nettoyage de la VM : `sudo chattr -i /srv/nas` |
| 5 | La section « Montages » du journal n'affichait rien pour `findmnt` | `findmnt` n'accepte qu'un seul point de montage ; avec deux, il n'affiche rien | `scripts/premier-essai.sh` corrigé : un `findmnt` par point de montage |

## Remarque

Le premier passage en échec a quand même formaté le disque de données (label `NAS-DATA`). Le passage suivant l'a reconnu et n'a pas reformaté : c'est le comportement attendu, détaillé au test 04.
