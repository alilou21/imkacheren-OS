FROM quay.io/fedora/fedora-silverblue:45

# Identité de la distro
RUN sed -i 's/^PRETTY_NAME=.*/PRETTY_NAME="imkacheren-OS 45"/' /usr/lib/os-release

# Paquets de base
RUN rpm-ostree install htop fastfetch vim-enhanced && \
    ostree container commit

# Fichiers perso (fond d'écran, logo, réglages)
COPY files/ /
RUN glib-compile-schemas /usr/share/glib-2.0/schemas
RUN dconf update

# Thème de démarrage imkacheren (basé sur spinner)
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
RUN bootc container lint
