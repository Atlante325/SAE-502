# Test 11 : sauvegarde automatique (systemd) et rétention

- **Objectif** : vérifier que la sauvegarde se lance par `systemd`, programmée à 2 h 00, et que la rétention (7 jours, 4 semaines) est appliquée.
- **Date** : 14 décembre 2026

## Résultat : validé

| Observation | Preuve |
|---|---|
| Lancement manuel du service à 09:13 | `systemctl start nas-backup.service` → `Sauvegarde terminée : 2026-12-14T09:13:49+01:00`, `Maintenance mode disabled`, `Finished nas-backup.service` (≈ 9 s) |
| Rétention appliquée | `to delete: 37 blobs / 12.303 KiB`, `removing 2 old packs`, `remaining: 506 blobs / 73.594 MiB` |
| Minuteur | `NEXT Tue 2026-12-15 02:00:00 CET` |
| **Exécution automatique** | `nas-backup.service` démarré à 08:42:22, `Sauvegarde terminée` à 08:42:35, `Finished` à 08:42:36, lancé par le **minuteur** (dernier déclenchement indiqué : 08:40:14) |

Les snapshots listés ensuite sont `9c3acd94` (3 déc.), `c7dab70a` (11 déc.) et `50dd7a35` (14 déc., 08:13:44 UTC = 09:13 en France).

## Explications

- Le déclenchement de 08:40 est celui de la **sauvegarde de 2 h manquée** : la VM était éteinte, et `Persistent=true` la rattrape au démarrage. Le service a démarré deux minutes plus tard, après Docker et les disques.
- La sauvegarde de 08:42 n'apparaît pas dans la liste : `--keep-daily 7` garde **un seul snapshot par jour**, le plus récent, donc celui de 09:13 a remplacé celui de 08:42. La preuve de son exécution est le **journal systemd**, pas la liste.
- Restic affiche l'heure en **UTC** (conteneur) alors que la VM est en `Europe/Paris` : un décalage d'une heure est normal en décembre.

## Problèmes rencontrés

| Problème | Cause | Solution |
|---|---|---|
| `bash: /opt/nas: Is a directory` | `cd` manquant devant `/opt/nas` | `cd /opt/nas && sudo docker compose --profile backup run --rm restic snapshots` |
| Le snapshot de 08:42 semblait manquer | Rétention : un snapshot par jour | Voir ci-dessus |
| Heures différentes entre `journalctl` et `restic snapshots` | UTC / heure locale | Comparer en tenant compte du fuseau |

## Remarque

La première exécution **de nuit**, à 2 h 00, n'a pas encore été observée : le rattrapage au démarrage et le lancement manuel du même service sont les preuves disponibles.
