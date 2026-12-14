# Premier essai : inventaire, rôles common / docker / storage

> Étape préparatoire. Elle ne constitue pas une validation du déploiement complet.

## Conditions
- VM de laboratoire Ubuntu Server 26.04, **sans données à conserver**, avec 3 disques VirtualBox (système, données, sauvegarde)
- Ansible installé sur la VM, dépôt cloné
- `storage_data_disk` et `storage_backup_disk` renseignés avec des chemins `/dev/disk/by-id/...`
- Prérequis complets : voir `PREREQUIS.md`

## Lancement
```bash
./scripts/premier-essai.sh
```
Les journaux sont écrits dans `docs/essai-1/` (à committer avec le retour).

## Résultat à compléter après exécution
| Élément | Attendu | Constaté |
|---|---|---|
| Inventaire (`ansible-inventory --graph`) | `nas` → `nas01` | |
| Syntaxe (`--syntax-check`) | OK | |
| Exécution 1 | `failed=0` | |
| Exécution 2 | `changed=0` | |
| Docker et plugin Compose installés | versions affichées | |
| `/srv/nas/data` et `/srv/nas/backup` montés (UUID dans fstab) | oui | |
| Disque système non touché | oui | |

## Test des protections de storage (à faire sur la VM de labo)
1. Mettre le **disque système** dans `storage_data_disk` → le playbook doit s'arrêter avec « DISQUE SYSTÈME », sans rien modifier.
2. Mettre le même disque pour données et sauvegarde → arrêt à la vérification des variables.
3. Relancer le playbook une 2e fois → aucune tâche de formatage exécutée (`skipping`).
4. Démonter `/srv/nas/data` puis lancer le rôle `nextcloud` → arrêt sur « Montage manquant ou incorrect ».

Coller ici les extraits de sortie correspondants.
