# Test 02 : le disque système est refusé

- **Objectif** : prouver que le rôle `storage` refuse un disque qui porte `/`, sans rien modifier.
- **Date** : décembre 2026 (date non relevée)
- **Commande** :
  ```bash
  ansible-playbook site.yml --tags storage -e storage_data_disk=/dev/disk/by-id/ata-VBOX_HARDDISK_VB072a3b73-4c2ffdaf
  ```
  (`ata-VBOX_HARDDISK_VB072a3b73-4c2ffdaf` = `/dev/sda`, le disque système de 25 Go)
- **Résultat attendu** : arrêt avec un message contenant « DISQUE SYSTÈME » et `/dev/sda`, avant tout formatage ou montage.

## Résultat : validé

Test validé par l'étudiant. **La sortie complète n'a pas été conservée dans cet échange** : à coller ici avant le rendu (`ansible-playbook ... | tee docs/essai-1/02-test-disque-systeme.log`).

## Problèmes rencontrés

Aucun signalé.

## Comment la protection fonctionne

Le rôle calcule le(s) disque(s) physique(s) qui portent `/` avec `findmnt` et `lsblk -rsn`, ce qui fonctionne aussi avec LVM. Il compare ensuite le chemin réel (`readlink -f`) de chaque disque configuré à cette liste et s'arrête par un `assert` si l'un d'eux y figure.
