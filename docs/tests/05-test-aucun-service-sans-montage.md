# Test 05 : aucun service ne démarre si un disque n'est pas monté

- **Objectif** : prouver que le rôle `nextcloud` s'arrête avant de créer un conteneur quand `/srv/nas/data` n'est pas monté, et que rien ne peut être écrit sur le disque système à la place.
- **Date** : 2 décembre 2026 (13:06)
- **Journal** : `docs/essai-1/05-test-sans-montage.log`

## Déroulement

```bash
sudo umount /srv/nas/data
findmnt /srv/nas/data
lsattr -d /srv/nas/data
sudo touch /srv/nas/data/test
ansible-playbook site.yml --tags nextcloud | tee docs/essai-1/05-test-sans-montage.log
```

## Résultat : validé

| Contrôle | Constaté |
|---|---|
| `findmnt /srv/nas/data` | aucune sortie : démonté |
| `lsattr -d /srv/nas/data` | `----i-----------------` : attribut immuable présent |
| `touch /srv/nas/data/test` | `Permission denied` : écriture impossible |
| Playbook | échec sur la tâche `storage : Les disques sont-ils montés ?` pour `/srv/nas/data` (`rc: 1`) ; `ok=2 changed=0 failed=1` : aucune tâche de conteneur lancée |

Le disque a ensuite été remonté (`sudo mount /srv/nas/data`) ; `findmnt` montre `/dev/sdb ext4 rw,noatime` et Docker est resté `active`.

## Problèmes rencontrés

| Problème | Explication |
|---|---|
| Le message de `touch` est « Permission denied », pas « Operation not permitted » comme annoncé | Le libellé dépend du noyau ; le blocage est effectif dans les deux cas |
| À ce stade, les variables `vault_*` n'existaient pas encore | Le contrôle des montages passe avant toute utilisation du vault, donc l'arrêt s'est produit au bon endroit |

## Limite

Le comportement de Docker pendant le démontage (`RequiresMountsFor`) n'a pas été observé : Docker est resté actif. Seul l'arrêt du playbook est démontré.
