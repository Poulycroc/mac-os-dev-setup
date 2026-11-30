# Mac mini : installation pas à pas

Serveur toujours allumé (T3 Code, Claude Code, OpenBot), branché sur la TV, clavier à récepteur USB.
`MacBook$` = à taper sur le MacBook, `mini$` = sur le mini. Remplace `<mini>` par le nom du mini
(Réglages > Général > Partage, en bas : `poulycroc-mini.local` par exemple).

## 0. La veille, sur le MacBook

Pousser cerebro, pour que le mini puisse le cloner. Le remote `github.com/Poulycroc/cerebro` n'a encore
aucune branche : vérifie que le repo existe et qu'il est **privé** (il contient tes clients), sinon crée-le
vide et privé sur GitHub. Puis :

```bash
MacBook$ git -C ~/cerebro push -u origin main
```

## 1. Premier démarrage du mini

1. Assistant macOS : même nom d'utilisateur que sur le MacBook (`poulycroc`).
2. FileVault : **oui**. Ouverture de session automatique : **non**.
3. Réglages > Affichage : choisir une taille de texte lisible sur la TV.

## 2. Outils de base et script

```bash
mini$ xcode-select --install
```

Attendre la fin de l'installation, puis :

```bash
mini$ git clone -b mini-setup https://github.com/Poulycroc/mac-os-dev-setup.git ~/Sites/Lab/mac-os-dev-setup
```

```bash
mini$ ~/Sites/Lab/mac-os-dev-setup/mini/setup.sh
```

Il demande le mot de passe (Homebrew, `sudo pmset`). Ça prend un moment. cerebro n'est pas encore
cloné à ce stade, c'est normal : on le fait à l'étape 4.

## 3. Clé SSH du mini (identité "Claude (mini)")

```bash
mini$ ssh-keygen -t ed25519 -C "claude-mini"
```

Entrée à chaque question (emplacement par défaut, une passphrase si tu veux).

```bash
mini$ pbcopy < ~/.ssh/id_ed25519.pub
```

La clé publique est dans le presse-papier. Colle-la :

- GitHub > repo `cerebro` > Settings > Deploy keys > Add, cocher **Allow write access**.
  (Clé limitée à cerebro, pas tout ton compte.)
- GitLab : dans le compte dédié au mini, Preferences > SSH Keys.

Identité git et signature des commits :

```bash
mini$ git config --global user.name "Claude (mini)"
```

```bash
mini$ git config --global user.email "<email du compte mini>"
```

```bash
mini$ git config --global gpg.format ssh
```

```bash
mini$ git config --global user.signingkey ~/.ssh/id_ed25519.pub
```

```bash
mini$ git config --global commit.gpgsign true
```

```bash
mini$ glab auth login
```

Choisir l'instance GitLab, coller le token du mini (pas le tien).

## 4. cerebro

```bash
mini$ CEREBRO_REMOTE=git@github.com:Poulycroc/cerebro.git ~/Sites/Lab/mac-os-dev-setup/mini/setup.sh
```

Le script se relance sans risque : il saute ce qui est déjà fait, clone cerebro dans `~/cerebro` et
installe les liens dans `~/.claude`.

## 5. Apps

1. **Tailscale** : ouvrir, se connecter. Installer l'app aussi sur le téléphone, même compte.
   Si `tailscale` n'existe pas dans le terminal : menu Tailscale > Settings > Install CLI.
   Admin Tailscale (navigateur) > DNS : activer MagicDNS et HTTPS Certificates. Puis :

   ```bash
   mini$ tailscale serve --bg ~/cerebro/artifacts
   ```

   Le téléphone ouvre `https://<mini>.<tailnet>.ts.net`. Jamais `tailscale funnel` (ce serait public).
2. **1Password** : se connecter, puis Réglages > Développeur > Intégrer avec le CLI.
3. **Claude Code** : `mini$ claude`, se connecter.
4. **Claude**, **T3 Code** : ouvrir, se connecter.
5. **OpenBot** : télécharger depuis son site, installer, se connecter.
6. Réglages > Général > Ouverture : ajouter T3 Code, Claude, OpenBot, Tailscale.

## 6. SSH depuis le MacBook

1. Mini : Réglages > Général > Partage > Session à distance : **activé**.
2. Copier la clé du MacBook (elle existe déjà, `~/.ssh/id_ed25519`). Demande le mot de passe du mini une fois :

   ```bash
   MacBook$ ssh-copy-id -i ~/.ssh/id_ed25519.pub poulycroc@<mini>
   ```

3. Tester, ça doit entrer **sans** mot de passe :

   ```bash
   MacBook$ ssh poulycroc@<mini>
   ```

4. Seulement si le test 3 marche, couper les mots de passe (sur le mini) :

   ```bash
   mini$ printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\n' | sudo tee /etc/ssh/sshd_config.d/100-keys-only.conf
   ```

5. Vérifier qu'une connexion sans clé est refusée (doit afficher `Permission denied`) :

   ```bash
   MacBook$ ssh -o PubkeyAuthentication=no poulycroc@<mini>
   ```

## 7. Test final

1. Redémarrer le mini, taper le mot de passe sur la TV.
2. Vérifier que T3, OpenBot, Claude et Tailscale se sont lancés seuls.
3. Depuis le téléphone, hors wifi (4G) : T3 répond, la page des artifacts s'ouvre.

Redémarrage prévu (mise à jour) sans retaper le mot de passe : `mini$ sudo fdesetup authrestart`.
