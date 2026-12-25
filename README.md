<p align="center"><img src="docs/logo.png" width="160" alt="Logo imkacheren-OS"></p>

# imkacheren-OS

Distribution Linux personnelle basée sur **Fedora Silverblue 45** (bureau GNOME, système atomique), construite avec bootc et publiée automatiquement par GitHub.

> Projet personnel, non affilié au projet Fedora ni à Red Hat.

## Ce qui est inclus

- Identité et visuels imkacheren-OS : logo de démarrage, écran de connexion, fond d'écran
- Thème sombre, accent bleu, boutons réduire/agrandir/fermer
- Dock : Firefox, Fichiers, Terminal, VS Code
- Codecs multimédia (RPM Fusion Free), VS Code
- Outils : htop, btop, fastfetch, vim, wget, p7zip, Distrobox
- Applis Flatpak installées au premier démarrage : LibreOffice, VLC, GIMP, OBS Studio (Flathub activé)

## Installation

1. Installer **Fedora Silverblue 45** (ISO officielle : https://fedoraproject.org/atomic-desktops/silverblue/).
2. Dans un terminal, basculer sur imkacheren-OS :
   ```bash
   sudo bootc switch ghcr.io/alilou21/imkacheren-os:latest
   ```
3. Redémarrer :
   ```bash
   systemctl reboot
   ```

Au premier démarrage, laisser la machine connectée à Internet quelques minutes pour l'installation des applis Flatpak.

## Variantes de bureau

| Bureau | Image | Commande d'installation |
|---|---|---|
| GNOME (par défaut) | `ghcr.io/alilou21/imkacheren-os` | `sudo bootc switch ghcr.io/alilou21/imkacheren-os:latest` |
| KDE Plasma | `ghcr.io/alilou21/imkacheren-os-kde` | `sudo bootc switch ghcr.io/alilou21/imkacheren-os-kde:latest` |
| Enlightenment | `ghcr.io/alilou21/imkacheren-os-enlightenment` | `sudo bootc switch ghcr.io/alilou21/imkacheren-os-enlightenment:latest` |

Pour la version KDE, partir de **Fedora Kinoite 45** (https://fedoraproject.org/atomic-desktops/kinoite/) au lieu de Silverblue. Garde le même bureau pendant toute la vie de ton installation : pour changer de bureau, refais une installation propre (ne pas utiliser `bootc switch` entre GNOME et KDE, les comptes système ne sont pas compatibles).
Pour la version Enlightenment, partir de Fedora Silverblue 45, comme pour GNOME. Elle contient aussi le bureau GNOME, au choix à l'écran de connexion. L'apparence imkacheren (barre, dock, fond d'écran) s'applique aux comptes créés après la bascule : crée un nouveau compte pour en profiter.


## Mises à jour

L'image est reconstruite chaque jour par GitHub Actions.

```bash
sudo bootc upgrade && systemctl reboot
```

En cas de problème, revenir à la version précédente :

```bash
sudo bootc rollback && systemctl reboot
```

## Ajouter des logiciels

Le système est en lecture seule. Pour installer des programmes :

- **Flatpak** (applis graphiques) : Logiciels ou `flatpak install`
- **Distrobox / Toolbx** (outils en ligne de commande, `dnf` dans un conteneur)
- **rpm-ostree install** (dernier recours, nécessite un redémarrage)

## Construire l'image soi-même

```bash
podman build -t imkacheren-os .
```

Les sources sont dans `Containerfile` et `files/`.
