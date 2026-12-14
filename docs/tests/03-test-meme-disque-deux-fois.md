# Test 03 : le même disque pour les données et la sauvegarde est refusé

- **Objectif** : prouver que les deux disques doivent être différents.
- **Date** : décembre 2026 (date non relevée)
- **Commande** :
  ```bash
  ansible-playbook site.yml --tags storage -e storage_backup_disk=/dev/disk/by-id/ata-VBOX_HARDDISK_VBeb7250fc-a1e708ed
  ```
  (`...VBeb7250fc-a1e708ed` = `/dev/sdb`, déjà utilisé pour les données)
- **Résultat attendu** : arrêt sur « Renseigner storage_data_disk et storage_backup_disk (deux disques DIFFÉRENTS) ».

## Résultat : validé

Test validé par l'étudiant. **La sortie complète n'a pas été conservée dans cet échange** : à coller ici avant le rendu.

## Problèmes rencontrés

Aucun signalé.

## Limite

Cette vérification compare les **chemins configurés**, avant résolution. Deux chemins différents pointant vers le même disque seraient détectés ailleurs, car chaque disque est ensuite traité par `disk.yml` et son label est contrôlé.
