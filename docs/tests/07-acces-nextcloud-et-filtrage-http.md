# Test 07 : accès à Nextcloud et filtrage du port 8080

- **Objectif** : vérifier que Nextcloud est accessible depuis le PC de démonstration et que le port publié par Docker est filtré pour les autres machines.
- **Date** : 3 décembre 2026

## Résultat : validé (avec une réserve)

| Contrôle | Constaté |
|---|---|
| Accès depuis le PC (`192.168.1.23`) à `http://192.168.1.25:8080` | Page Nextcloud affichée, connexion `admin` réussie (« Non sécurisé » : HTTP) |
| `sudo iptables -S DOCKER-USER` | règle `RETURN` pour `192.168.1.23/32` sur le port 8080, puis règle `DROP` sur le port 8080, puis `RETURN` final |
| Téléphone sur le même réseau | page non affichée : bloqué |

**Réserve** : le téléphone n'a été testé que dans le sens « non autorisé = bloqué ». La preuve inverse (le téléphone passe quand on l'autorise et le PC est bloqué) n'a pas été faite. Procédure : `ansible-playbook site.yml --tags security --ask-vault-pass -e demo_client_ip=ADRESSE_TELEPHONE`, puis remettre l'adresse du PC.

## Problèmes rencontrés

| # | Problème | Explication | Statut |
|---|---|---|---|
| 1 | UFW ne filtre pas les ports publiés par Docker | Docker écrit ses règles NAT/FORWARD avant UFW | Filtrage réalisé dans la chaîne `DOCKER-USER` par `nas-docker-firewall.service` |
| 2 | Les règles ne suivent pas un changement d'adresse | Elles sont écrites au déploiement avec l'adresse détectée ce jour-là | Relancer `./scripts/deploy.sh` après chaque changement de réseau |
| 3 | Le port 22 (SSH) reste ouvert à tout le réseau | Seul le port 8080 est restreint | Limite connue, à citer à l'oral |
| 4 | Les règles UFW du port 8080 s'accumulent à chaque nouvelle adresse | La tâche UFW ajoute sans supprimer les anciennes règles | Sans effet sur l'accès (`DOCKER-USER` décide) ; nettoyage manuel avec `sudo ufw status numbered` |
| 5 | Une extension VPN du navigateur modifierait l'adresse source du PC | Le PC serait bloqué | Désactiver le VPN pendant la démonstration |

## Changements de réseau constatés

| Date | NAS | PC | Suite |
|---|---|---|---|
| 3 déc. | `192.168.1.25` | `192.168.1.23` | déploiement initial |
| entre le 3 et le 11 déc. (date non relevée) | `172.16.212.85` | `172.16.212.116` | `./scripts/deploy.sh` relancé, déploiement réussi |
| 14 déc. | `10.24.111.85` | `10.24.111.107` | sauvegarde seule relancée (`--tags backup`) ; **mise à jour de `security,nextcloud` à confirmer** |
