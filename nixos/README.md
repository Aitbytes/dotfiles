# nixos-config — Inspiron 5491 (NixOS 26.05 + KDE Plasma 6)

Flake NixOS + home-manager pour le Dell Inspiron 5491. Sans LUKS (disque en clair),
btrfs avec sous-volumes, systemd-boot.

## Arborescence
```
flake.nix
modules/{common,desktop-kde,networking,virtualisation,fonts,packages}.nix
home/{default,kde,shell,packages}.nix
hosts/inspiron/{default,hardware-configuration}.nix
```

## Déploiement
1. Copier ce dossier dans `~/dotfiles/nixos/` (aujourd'hui vide) puis pousser le repo dotfiles.
2. À l'installation : `nixos-install --flake /mnt/etc/nixos#inspiron --no-root-password`
   (ou `nixos-generate-config` puis fusionner `hardware-configuration.nix` et remplacer
   `<BTRFS-UUID>` / `<ESP-UUID>` par les valeurs de `blkid`).
3. Après installation : `sudo nixos-rebuild switch --flake ~/dotfiles/nixos#inspiron`.

## Points d'attention
- **`sof-firmware`** est indispensable pour l'audio (Realtek ALC3204). Déjà dans `hardware-configuration.nix`.
- **Pas de `fprintd`** : ce laptop n'a pas de lecteur d'empreinte.
- **`pi`** vient du flake `llm-agents` (épinglé via `flake.lock`). `t3` vient de nixpkgs.
- **Secrets hors du store** : `~/.pi/agent/auth.json`, `~/.ssh`, etc. ne sont pas gérés ici.
- **Brave** est libre (MPL-2.0). `google-chrome`/`obsidian`/etc. nécessitent `allowUnfreePredicate` (déjà listé).
- Vérifier les noms d'options après le premier `nix flake check` : les attrs `kdePackages.*`
  et `nerdfonts` évoluent selon les releases.
