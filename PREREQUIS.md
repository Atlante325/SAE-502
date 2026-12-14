# Prérequis du déploiement

À valider **avant** de lancer le playbook. À exécuter uniquement sur une **VM de laboratoire** :
le rôle `storage` formate des disques.

## 1. VM VirtualBox

- Ubuntu Server 26.04 installé uniquement sur le disque 1, avec 2 vCPU et 4 Go de RAM.
- Trois disques virtuels :

  | Disque | Taille | Usage | État requis |
  |---|---|---|---|
  | 1 | 25 Go | Système | Ubuntu installé |
  | 2 | 5 Go | Données | **Vierge** (ni partition, ni formatage) |
  | 3 | 10 Go | Sauvegarde | **Vierge** (ni partition, ni formatage) |

  Un disque déjà utilisé est refusé volontairement par le rôle `storage`.
- Réseau en mode pont (ou réseau hôte) : la VM doit avoir une IP joignable depuis le poste de démonstration.
- Un snapshot VirtualBox pris avant le premier lancement.
- Console VirtualBox accessible, pour reprendre la main en cas d'erreur de pare-feu ou de SSH.

## 2. Disques

Les disques 2 et 3 doivent apparaître avec un chemin stable dans `/dev/disk/by-id/`
(typiquement `ata-VBOX_HARDDISK_VB...`). Ce chemin est celui à renseigner dans les variables.
S'il n'apparaît pas, passer les disques en contrôleur SATA dans VirtualBox.

## 3. Accès Internet depuis la VM

La VM doit joindre :

- `archive.ubuntu.com` (paquets Ubuntu)
- `download.docker.com` (dépôt et clé Docker)
- Docker Hub (images Nextcloud, PostgreSQL, Redis, Restic)

Remarque : juste après l'installation, Ubuntu peut verrouiller `apt` quelques minutes.
En cas d'erreur de verrou `dpkg`, patienter puis relancer.

## 4. Outils sur la VM

- Un utilisateur avec `sudo`.
- Installation :
  ```bash
  sudo apt install ansible git
  # si des collections manquent :
  ansible-galaxy collection install -r requirements.yml
  ```
- Le dépôt présent sur la VM (`git clone` ou copie de l'archive).

## 5. Variables à renseigner

Dans `group_vars/nas/main.yml` :

| Variable | Valeur à mettre |
|---|---|
| `storage_data_disk` | chemin `/dev/disk/by-id/...` du disque 2 |
| `storage_backup_disk` | chemin `/dev/disk/by-id/...` du disque 3 |
| `nextcloud_allowed_cidrs` | réseau du **poste de démonstration** (sinon le pare-feu bloque votre propre accès) |
| `trusted_domains` | IP de la VM, en plus de `localhost` |

Secrets (comptes et données de **test** uniquement) :

```bash
cp group_vars/nas/vault.yml.example group_vars/nas/vault.yml
ansible-vault encrypt group_vars/nas/vault.yml
```

Le mot de passe du vault doit être noté et conservé **hors de la VM**.

Laisser `ssh_disable_password_auth: false` tant que la connexion SSH par clé n'est pas confirmée.

## 6. Poste de test réseau

Le filtrage du port Nextcloud ne se prouve que depuis l'extérieur de la VM. Prévoir :

- un poste **autorisé** (navigateur ou `curl`) ;
- idéalement un poste ou une adresse **non autorisée**, pour constater le blocage.

## Commandes de contrôle (avant le premier lancement)

```bash
lsb_release -ds                         # Ubuntu 26.04
lsblk                                   # 3 disques, les disques 2 et 3 sans partition
ls -l /dev/disk/by-id/ | grep -i vbox   # chemins des disques
ip -br a                                # IP de la VM
ping -c2 download.docker.com            # accès Internet
ansible --version && git --version      # outils installés
```

## Checklist

- [ ] VM de labo, snapshot VirtualBox pris
- [ ] Ubuntu 26.04 sur le disque 1 ; disques 2 et 3 vierges
- [ ] Réseau en pont, IP de la VM connue
- [ ] Accès Internet depuis la VM
- [ ] Ansible et Git installés
- [ ] Chemins `by-id` des disques renseignés dans `main.yml`
- [ ] `nextcloud_allowed_cidrs` et `trusted_domains` renseignés
- [ ] `vault.yml` créé, chiffré, mot de passe noté hors de la VM
- [ ] Poste de test réseau disponible

## Ordre conseillé

1. Snapshot, puis `./scripts/premier-essai.sh` (rôles `common`, `docker`, `storage`, sans vault).
2. Si le 2e passage affiche `changed=0` et que les disques sont montés : déploiement complet avec
   `ansible-playbook site.yml --ask-vault-pass`.
