# Journal des tests

Un fichier par test réalisé sur la VM de laboratoire (Ubuntu Server 26.04, VirtualBox), avec les résultats constatés et les problèmes rencontrés. Les journaux bruts sont dans `docs/essai-1/`.

| N° | Test | Résultat | Fiche |
|---|---|---|---|
| 01 | Premier essai : inventaire, `common`, `docker`, `storage` | Validé (`changed=0` au 2e passage) | [01](01-premier-essai.md) |
| 02 | Le disque système est refusé | Validé (sortie à joindre) | [02](02-test-disque-systeme-refuse.md) |
| 03 | Le même disque deux fois est refusé | Validé (sortie à joindre) | [03](03-test-meme-disque-deux-fois.md) |
| 04 | Pas de reformatage à la 2e exécution | Validé | [04](04-test-pas-de-reformatage.md) |
| 05 | Aucun service sans disque monté | Validé | [05](05-test-aucun-service-sans-montage.md) |
| 06 | Déploiement complet (6 rôles) | Validé (`ok=87 changed=20 failed=0`) | [06](06-deploiement-complet.md) |
| 07 | Accès Nextcloud et filtrage du port 8080 | Validé, avec une réserve | [07](07-acces-nextcloud-et-filtrage-http.md) |
| 08 | Idempotence du déploiement complet | Validé (`PLAY RECAP` à joindre) | [08](08-idempotence-deploiement-complet.md) |
| 09 | Contenu d'une sauvegarde (fichiers, configuration, dump) | Validé | [09](09-sauvegarde-contenu-du-snapshot.md) |
| 10 | Restauration vérifiée dans Nextcloud | Validé (sorties des scripts à joindre) | [10](10-restauration-verifiee-dans-nextcloud.md) |
| 11 | Sauvegarde automatique et rétention | Validé | [11](11-sauvegarde-automatique-et-retention.md) |
| 12 | Secret Restic reconstruit depuis le vault | Validé | [12](12-secret-restic-reconstruit-depuis-le-vault.md) |

## Défauts du dépôt découverts et corrigés pendant les tests

| Défaut | Découvert au test | Correction |
|---|---|---|
| L'attribut immuable (`chattr +i`) était posé sur `/srv/nas` en plus du point de montage | 01 | Dossier parent créé sans attribut (`roles/storage/tasks/disk.yml`) |
| `findmnt` avec deux arguments n'affichait rien | 01 | Un `findmnt` par point de montage |
| `SSH_CLIENT: unbound variable` dans `deploy.sh` | 06 | `${SSH_CLIENT:-}` |
| `deploy.sh` s'arrêtait en silence sans route réseau | 06 | `\|\| true` sur la détection de l'IP |
| La restauration bloquait sur `read-only file system` (verrou Restic) | 10 | `--no-lock` dans `nas-restore.sh.j2` |

## Preuves encore à joindre avant le rendu

- Sorties complètes des tests 02 et 03.
- `PLAY RECAP` du second déploiement complet (test 08).
- Sorties de `nas-restore.sh` et de `nas-verify-download.sh` (test 10).
- Preuve directe du redémarrage : `findmnt /srv/nas/data`, `findmnt /srv/nas/backup` et `docker compose ps` après un `sudo reboot`. À ce jour, seule la sauvegarde de 08:42 le 14 décembre le prouve indirectement.
- Test du filtrage dans le sens inverse (téléphone autorisé, PC bloqué), si on veut une preuve complète.
- Première exécution de nuit à 2 h 00.
