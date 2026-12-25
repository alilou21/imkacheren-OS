ARG BASE_IMAGE=quay.io/fedora/fedora-silverblue:45
FROM ${BASE_IMAGE}
ARG DESKTOP=gnome
ARG EXTRA=

# Identité de la distro
RUN sed -i -e 's/^PRETTY_NAME=.*/PRETTY_NAME="imkacheren-OS 45"/' -e 's/^LOGO=.*/LOGO=imkacheren-logo/' /usr/lib/os-release

# Dépôts : RPM Fusion Free + VS Code
COPY files/common/etc/yum.repos.d/ /etc/yum.repos.d/
RUN rpm-ostree install --idempotent distribution-gpg-keys && \
    ostree container commit

# Paquets : outils et VS Code
RUN rpm-ostree install --idempotent \
      htop distrobox fastfetch vim-enhanced btop wget p7zip p7zip-plugins \
      code && \
    ostree container commit

# Codecs multimédia (partie Fedora)
RUN rpm-ostree install --idempotent gstreamer1-plugins-ugly gstreamer1-plugin-libav && \
    ostree container commit

# Codecs RPM Fusion : essai séparé, car RPM Fusion peut être en avance sur Fedora.
# En cas d'échec, l'image est quand même construite et le prochain build réessaiera.
RUN rpm-ostree install --idempotent libavcodec-freeworld gstreamer1-plugins-bad-freeworld && \
    ostree container commit || echo "ATTENTION : codecs RPM Fusion non installes (RPM Fusion en avance sur Fedora)"

# Variante Enlightenment : ajoutée par-dessus GNOME, choisie comme session à la connexion
RUN if [ "$EXTRA" = "enlightenment" ]; then \
      rpm-ostree install --idempotent enlightenment terminology cairo-dock \
        dbus-tools xorg-x11-server-Xorg xorg-x11-drv-libinput && \
      ostree container commit; \
    fi

# Fichiers communs (fond d'écran, logos, service Flatpak) puis fichiers du bureau choisi
COPY files/common/ /
RUN chmod +x /usr/lib/systemd/system-generators/imkacheren-graphical
COPY files/${DESKTOP}/ /
COPY files/enlightenment/ /tmp/imk-e/
RUN if [ "$EXTRA" = "enlightenment" ]; then cp -a /tmp/imk-e/. / ; fi && rm -rf /tmp/imk-e
RUN if [ "$EXTRA" = "enlightenment" ]; then sed -i 's/^Session=.*/Session=enlightenment/' /usr/share/accountsservice/user-templates/standard /usr/share/accountsservice/user-templates/administrator; fi
RUN if [ "$EXTRA" = "enlightenment" ]; then rpm-ostree install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm && rpm-ostree install cairo-dock-freeworld && ostree container commit; fi
RUN if [ "$DESKTOP" = "gnome" ]; then \
      glib-compile-schemas /usr/share/glib-2.0/schemas && dconf update; \
    fi
RUN chmod +x /usr/libexec/imkacheren-flatpak-setup && \
    systemctl enable imkacheren-flatpak-setup.service
RUN if [ "$DESKTOP" = "kde" ]; then chmod +x /usr/libexec/imkacheren-kde-firstlogin; fi
RUN if [ "$DESKTOP" = "kde" ]; then rpm-ostree override remove kaccounts-fedora && ostree container commit; fi
RUN if [ "$DESKTOP" = "kde" ]; then sed -i 's/^Image=Fedora$/Image=imkacheren/' /usr/share/plasma/look-and-feel/*/contents/defaults; fi
RUN if [ "$DESKTOP" = "kde" ]; then sed -i 's#/usr/share/wallpapers/Fedora/#/usr/share/wallpapers/imkacheren/#g' /usr/lib/plasmalogin/defaults.conf; fi

# Plymouth : s'assurer que le thème spinner existe (absent de certaines bases)
RUN rpm -q plymouth-theme-spinner >/dev/null 2>&1 || \
    (rpm-ostree install plymouth-theme-spinner && ostree container commit)

# Thème de démarrage imkacheren
RUN T=/usr/share/plymouth/themes && \
    cp -a $T/spinner $T/imkacheren && \
    mv $T/imkacheren/spinner.plymouth $T/imkacheren/imkacheren.plymouth && \
    cp /usr/share/imkacheren/boot-logo.png $T/imkacheren/watermark.png && \
    sed -i -e 's/^Name=.*/Name=imkacheren-OS/' \
           -e 's#^ImageDir=.*#ImageDir=/usr/share/plymouth/themes/imkacheren#' \
           -e '/^WatermarkVerticalAlignment=/d' \
           -e '/^WatermarkHorizontalAlignment=/d' \
           -e '/^VerticalAlignment=/d' \
           -e '/^\[two-step\]/a WatermarkHorizontalAlignment=.5\nWatermarkVerticalAlignment=.42\nVerticalAlignment=.82' \
           $T/imkacheren/imkacheren.plymouth && \
    printf '[Daemon]\nTheme=imkacheren\n' > /etc/plymouth/plymouthd.conf

# Reconstruire l'initramfs pour y inclure le thème
RUN KVER=$(ls /usr/lib/modules | head -n1) && \
    DRACUT_NO_XATTR=1 dracut --no-hostonly --kver "$KVER" --reproducible --zstd \
      --add ostree -f "/usr/lib/modules/$KVER/initramfs.img" && \
    chmod 0600 "/usr/lib/modules/$KVER/initramfs.img"

# Vérification de l'image
RUN rpm-ostree install --idempotent byobu neovim vim-enhanced 7zip unar zip unzip && ostree container commit
RUN if [ "$DESKTOP" = "kde" ]; then rpm-ostree install --idempotent kwrite kcalc gwenview okular ark; else rpm-ostree install --idempotent gnome-text-editor gnome-calculator loupe papers file-roller; fi && ostree container commit
RUN systemctl enable sshd
RUN bootc container lint
