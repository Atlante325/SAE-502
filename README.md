# SAE-502 : NAS automatisé (Ansible + Docker + Nextcloud)

Automatisation de déploiement d'un NAS sur une VM Ubuntu Server 26.04 (VirtualBox).
Ansible configure la machine ; tous les services tournent dans des conteneurs Docker.

> **Périmètre :** environnement de démonstration / laboratoire. Comptes et données de **test uniquement**.

## État d'avancement
| Élément | Écrit | Testé sur VM de labo |
|---|---|---|
| Inventaire, `ansible.cfg`, `site.yml` | oui | validé (tests 01, 06) |
| Rôles `common`, `docker`, `storage` | oui | validé (tests 01 à 05) |
| Rôle `security` (UFW, `DOCKER-USER`) | oui | validé (test 07, réserve indiquée) |
| Rôles `nextcloud`, `backup` | oui | validé (tests 06, 09, 11, 12) |
| Restauration vérifiée dans l'application | oui | validé (test 10) |

Détail de chaque test et problèmes rencontrés : **[docs/tests/](docs/tests/README.md)**.

## Prérequis
Voir **[PREREQUIS.md](PREREQUIS.md)** (checklist complète à valider avant tout déploiement). Résumé :
- VM Ubuntu Server 26.04, 4 Go de RAM, 3 disques : système, données (5 Go), sauvegarde (10 Go)
- Ansible installé **sur la VM** : `sudo apt install ansible git` (collections incluses) ou `pip install ansible`
- Si les collections manquent : `ansible-galaxy collection install -r requirements.yml`

## Installation
```bash
git clone https://github.com/Atlante325/SAE-502.git && cd SAE-502

# 1. Identifier les disques (chemins stables)
ls -l /dev/disk/by-id/ ; lsblk
#    -> renseigner storage_data_disk et storage_backup_disk dans group_vars/nas/main.yml

# 2. Secrets (comptes de TEST)
cp group_vars/nas/vault.yml.example group_vars/nas/vault.yml
ansible-vault encrypt group_vars/nas/vault.yml

# 3. Adapter nextcloud_allowed_cidrs et trusted_domains (voir « Accès HTTP »)

# 4. Déploiement
ansible-playbook site.yml --ask-vault-pass
ansible-playbook site.yml --ask-vault-pass      # 2e passage : changed=0 attendu
```
Premier essai partiel (sans vault) : `./scripts/premier-essai.sh` (voir `docs/essai-1.md`).

## Versions des images (épinglées)
Définies dans `group_vars/nas/main.yml` ; aucune image n'utilise `latest`.

| Service | Image | Remarque |
|---|---|---|
| Nextcloud | `nextcloud:35.0.2-apache` | version exacte |
| PostgreSQL | `postgres:16-alpine` | version majeure fixée (les mises à jour mineures sont compatibles) |
| Redis | `redis:7.4-alpine` | branche fixée |
| Restic | `restic/restic:0.18.1` | version exacte |

Compatibilité : **à confirmer lors du premier essai complet** : `docker compose images` et `docker compose ps` doivent montrer les versions ci-dessus et des conteneurs sains ; reporter le résultat dans `docs/`.
Mise à jour = changer le tag, relancer le playbook (jamais de saut de version majeure de Nextcloud).

## Protections du rôle storage
1. **Disques désignés explicitement** par chemin `/dev/disk/by-id/...` (jamais déduits, jamais `/dev/sdX`). Variables vides = arrêt.
2. **Exclusion du disque système** : le rôle calcule le(s) disque(s) physique(s) portant `/` (LVM compris) et refuse si l'un des deux disques en fait partie. Les deux disques doivent aussi être différents.
3. **Refus de toucher un disque déjà utilisé** : table de partitions ou système de fichiers existant avec un autre label → arrêt, aucun formatage.
4. **Pas de reformatage à la 2e exécution** : formatage uniquement si le disque est totalement vierge ; sinon le label `NAS-DATA` / `NAS-BACKUP` est reconnu et la tâche est ignorée.
5. **Montage par UUID** dans `/etc/fstab`, **sans `nofail`**. Le point de montage non monté est protégé en écriture (`chattr +i`).
6. **Contrôle avant démarrage des services** : un fichier témoin `.nas-disk` est vérifié sur chaque disque (rôles `nextcloud` et `backup`, script de sauvegarde). Docker est aussi conditionné aux montages (`RequiresMountsFor`) : sans disques, rien ne démarre.

## Sauvegarde
Quotidienne (minuteur systemd `nas-backup.timer`, 02:00), script `/usr/local/sbin/nas-backup.sh`.

**Contenu d'un snapshot cohérent** (pris pendant le mode maintenance de Nextcloud) :
- données utilisateur : `html/data`
- **configuration** : `html/config` (contient `instanceid`, `secret`, `passwordsalt`, indispensables à la restauration), `custom_apps`, `themes`
- **dump PostgreSQL** : `nextcloud.sql`, pris dans la même fenêtre de maintenance

Dépôt Restic : `/srv/nas/backup/restic-repo`. Rétention : 7 jours + 4 semaines.
Lancement manuel : `sudo /usr/local/sbin/nas-backup.sh` ; liste : `docker compose --profile backup run --rm restic snapshots` (depuis `/opt/nas`).

## Conservation du secret Restic
Sans le mot de passe du dépôt, les sauvegardes sont **définitivement illisibles**.
- Il est stocké chiffré dans `group_vars/nas/vault.yml` (ansible-vault, versionné dans Git) et déployé dans `/etc/nas/restic-password` (0600).
- Le **mot de passe du vault** est conservé **hors de la VM** (gestionnaire de mots de passe de l'équipe + copie hors ligne).
- **Reconstruction** : nouvelle VM → cloner le dépôt → mot de passe du vault → `ansible-playbook site.yml` (le fichier de mot de passe est recréé) → rattacher le disque de sauvegarde → restaurer.
- Test à faire : supprimer `/etc/nas/restic-password`, relancer le playbook, vérifier que `restic snapshots` fonctionne encore.

## Restauration et vérification dans l'application
```bash
sudo /usr/local/sbin/nas-restore.sh latest      # ou un ID de snapshot
```
Le script restaure fichiers + configuration (dépôt monté en lecture seule, donc `restic --no-lock`), recharge le dump PostgreSQL, redémarre Nextcloud puis lance `maintenance:data-fingerprint`.

**Vérification obligatoire (pas seulement sur le disque)** :
1. Dans l'interface web, envoyer `test-restauration.txt` ; noter son SHA-256 (`sha256sum`).
2. Lancer une sauvegarde, puis **supprimer le fichier dans Nextcloud et vider la corbeille**.
3. Restaurer avec `nas-restore.sh`.
4. Dans l'interface web : le fichier est **visible** et se **télécharge** ; comparer le SHA-256 du fichier téléchargé.
5. Contrôle scripté : `sudo nas-verify-download.sh UTILISATEUR MOT_DE_PASSE /test-restauration.txt SHA256`

Joindre captures d'écran et sorties dans `docs/`.

## Accès HTTP : restriction
Le socle utilise **HTTP sans chiffrement** : usage limité au poste de démonstration ou à un réseau de laboratoire isolé, avec uniquement des comptes et données de test.

⚠ **UFW ne filtre pas les ports publiés par Docker** (Docker écrit ses règles avant UFW). Le filtrage réel est fait dans la chaîne `DOCKER-USER` par `nas-docker-firewall.service` : seules les sources de `nextcloud_allowed_cidrs` atteignent le port Nextcloud.

Vérification réelle (à faire et à documenter) :
```bash
# Depuis un poste AUTORISÉ : réponse attendue
curl -m 5 -sI http://IP_DU_NAS:8080/status.php
# Depuis un poste NON autorisé (autre réseau/adresse) : timeout attendu
curl -m 5 -sI http://IP_DU_NAS:8080/status.php
# Sur le NAS : règles chargées
sudo iptables -S DOCKER-USER
```
Le playbook vérifie aussi la présence des règles (`security/tasks/verify.yml`). Option complémentaire : `nextcloud_bind_ip` pour ne publier que sur l'interface de labo.

## Changement de réseau (adresses IP)
Aucune adresse IP n'est à écrire dans les fichiers : elles sont détectées au lancement.

| Adresse | Détection | Forçage |
|---|---|---|
| IP du NAS (`trusted_domains`) | route par défaut de la VM | `-e nas_ip=192.168.x.x` |
| Poste autorisé (filtrage du port 8080) | adresse de la session SSH en cours | `-e demo_client_ip=192.168.x.x` |

Lancement recommandé, depuis une session SSH ouverte **sur le poste de démonstration** :
```bash
./scripts/deploy.sh          # affiche les deux adresses détectées, demande confirmation
```
Depuis la console VirtualBox (pas de session SSH), indiquer le poste : `CLIENT_IP=192.168.x.x ./scripts/deploy.sh`.
Si l'adresse change (nouveau réseau), relancer simplement le script : le pare-feu et les domaines de confiance Nextcloud sont remis à jour.

## Idempotence
`ansible-playbook site.yml` deux fois de suite : le 2e passage doit afficher `changed=0` (ou un nombre expliqué, à commenter dans `docs/`).

## Structure
```
site.yml  ansible.cfg  requirements.yml  PREREQUIS.md
inventory/hosts.yml            (localhost, connexion locale)
group_vars/nas/                (main.yml, vault.yml.example)
roles/  common security docker storage nextcloud backup
scripts/premier-essai.sh       docs/essai-1.md
```
