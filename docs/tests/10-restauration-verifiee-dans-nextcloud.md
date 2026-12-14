# Test 10 : restauration vérifiée dans l'application

- **Objectif** : après suppression **définitive** d'un fichier dans Nextcloud, le restaurer depuis Restic et prouver qu'il redevient visible et téléchargeable dans l'application, avec le contenu attendu (et pas seulement sur le disque).
- **Date** : à préciser (le snapshot `c7dab70a` du 11 déc. 2026 est probablement la sauvegarde restaurée)
- **Fichier de test** : `empreinte-fichier.txt`, SHA-256 de référence relevé **sur le serveur** : `5cfe322ce37c8faf40b2924d2535a6dc831be148d60c97da97f743de8b01ca5e`

## Déroulement

1. Sauvegarde fraîche, contrôle du contenu du snapshot (test 09), snapshot VirtualBox `avant-restauration`.
2. Suppression du fichier dans Nextcloud, puis suppression définitive dans « Fichiers supprimés ».
3. `sudo /usr/local/sbin/nas-restore.sh latest` (réponse `oui`).
4. Vérification dans l'interface web et sur le PC.

## Résultat final : validé

| Contrôle | Constaté |
|---|---|
| Fichier dans l'interface Nextcloud après restauration | **visible** |
| Téléchargement sur le PC | fichier téléchargé, **contenu correct** (vérifié par l'étudiant) |

**Preuves à joindre avant le rendu** : la sortie de `nas-restore.sh` (ligne `Summary: Restored ... files/dirs`), et le résultat de `nas-verify-download.sh admin MOT_DE_PASSE /empreinte-fichier.txt 5cfe322c...` (`OK (visible)` puis `OK (empreinte identique ...)`), qui n'a pas été reproduit dans cet échange.

## Problèmes rencontrés

| # | Problème | Cause | Solution |
|---|---|---|---|
| 1 | Le script restait bloqué, avec en boucle `Save(<lock/...>) returned error, retrying ... read-only file system` | Le conteneur `restic-restore` monte le dépôt en **lecture seule** (`:ro`, volontaire : une restauration ne doit pas pouvoir modifier les sauvegardes), mais Restic écrit par défaut un verrou dans le dépôt, même pour lire | Option `--no-lock` ajoutée à la commande de restauration dans `roles/backup/templates/nas-restore.sh.j2` **et** dans `/usr/local/sbin/nas-restore.sh` (si on ne corrige que le script installé, le déploiement suivant le remplace par la version fautive). Reproduit et corrigé sur un dépôt de test en lecture seule |
| 2 | Pendant le blocage, Nextcloud était **arrêté** | Le script avait déjà arrêté les conteneurs `app` et `cron` avant l'échec | `Ctrl+C`, correction, puis relance du script, qui redémarre les conteneurs |
| 3 | `nas-restore.sh` n'avait jamais été exécuté en vrai | Seule sa syntaxe avait été contrôlée | Premier essai réel : c'est ce qui a révélé le défaut n° 1 |

## Limite

`--no-lock` ne protège pas contre une purge concurrente du dépôt : ne pas lancer une restauration pendant la sauvegarde de 2 h 00.
