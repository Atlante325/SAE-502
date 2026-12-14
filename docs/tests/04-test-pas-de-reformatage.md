# Test 04 : pas de reformatage à la deuxième exécution

- **Objectif** : prouver qu'un disque déjà formaté et rempli n'est pas reformaté quand on relance le rôle `storage`.
- **Journal** : `docs/essai-1/04-test-no-reformat.log`

## Déroulement

1. Création d'un fichier sur le disque de données : `echo "donnee de test protection" | sudo tee /srv/nas/data/test-protection.txt`
2. Relance : `ansible-playbook site.yml --tags storage | tee docs/essai-1/04-test-no-reformat.log`
3. Contrôle des UUID, de l'empreinte et du contenu du fichier.

## Résultat : validé

| Contrôle | Constaté |
|---|---|
| Tâche « Formatage UNIQUEMENT si le disque est vierge » | `skipping` pour `[data]` (ligne 45) et `[backup]` (ligne 90) |
| UUID `sdb` | `a632a5e4-d6b5-4820-8624-256b2f5a2c02` (identique à celui du `fstab` du premier déploiement) |
| UUID `sdc` | `5c49d605-f6d0-4ce2-9c05-0256681de479` (identique) |
| Fichier `test-protection.txt` | présent, contenu `donnee de test protection` |
| SHA-256 | `138d412aea76389ae83871237e55233ba8d533b3eaf8ac3df68fb6a245ba6c00`, valeur recalculée indépendamment pour ce contenu |

Un reformatage aurait généré de nouveaux UUID et supprimé le fichier.

## Problèmes rencontrés

| Problème | Explication |
|---|---|
| Les UUID et l'empreinte **d'avant** le test n'avaient pas été notés | Les UUID du `fstab` (écrits au premier déploiement) ont servi de référence ; l'empreinte a été recalculée à partir du contenu connu du fichier |
| La commande a été lancée en `root` (invite `root@nas01`) | Sans conséquence pour ce test ; les lancements suivants du script de déploiement demandent l'adresse du poste en `root` (voir test 06) |

Le fichier de test a été supprimé après le test (`sudo rm /srv/nas/data/test-protection.txt`).
