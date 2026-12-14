# Test 08 : idempotence du déploiement complet

- **Objectif** : relancer le déploiement complet et constater que rien ne change.
- **Date** : décembre 2026 (date non relevée)
- **Commande** : `./scripts/deploy.sh | tee docs/essai-1/07-deploiement-2.log`

## Résultat : validé d'après l'étudiant

L'étudiant a constaté, au second déploiement, « pas de `changed` ni de `failed`, que des `ok` et `skipped` ».

**Le `PLAY RECAP` complet n'a pas été conservé dans cet échange** : à coller ici avant le rendu (`changed=0` attendu).

## Problèmes rencontrés

| Problème | Explication |
|---|---|
| Certaines tâches n'ont pas de sens à rejouer | Les tâches de lecture (`command` avec `changed_when: false`) sont toujours « ok » ; les formatages sont `skipping` (disque déjà formaté) |
| Un changement d'adresse IP provoque des `changed` légitimes | Les règles du pare-feu et les domaines de confiance sont réécrits : ne pas comparer deux déploiements sur deux réseaux différents |

## Voir aussi

- Test 01 : premier essai (`common`, `docker`, `storage`), second passage `changed=0`.
- Test 12 : relance partielle `--tags backup`, un seul `changed` attendu et justifié.
