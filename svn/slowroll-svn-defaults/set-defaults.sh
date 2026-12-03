#!/bin/sh
# Apply Slovenian defaults on first installation of slowroll-svn-defaults.
#
# Agama derives its initial language, keyboard and timezone from the live
# system.  When this package is part of the live installer image, these
# settings therefore become the installer defaults as well.
#
# The script is only called on first installation, so user changes are not
# overwritten on upgrades.

set -eu

# System locale
cat > /etc/locale.conf <<'EOF'
LANG=sl_SI.UTF-8
EOF

# Console keyboard and font
cat > /etc/vconsole.conf <<'EOF'
KEYMAP=slovene
FONT=lat2-16
EOF

# Timezone
ln -sf /usr/share/zoneinfo/Europe/Ljubljana /etc/localtime

# X11/Wayland keyboard layout
mkdir -p /etc/X11/xorg.conf.d
cat > /etc/X11/xorg.conf.d/00-keyboard.conf <<'EOF'
Section "InputClass"
        Identifier "system-keyboard"
        MatchIsKeyboard "on"
        Option "XkbLayout" "si"
EndSection
EOF

# Legacy YaST configuration (still read by some tools)
if [ -f /etc/sysconfig/language ]; then
    if grep -q '^RC_LANG=' /etc/sysconfig/language; then
        sed -i 's/^RC_LANG=.*/RC_LANG="sl_SI.UTF-8"/' /etc/sysconfig/language
    else
        printf 'RC_LANG="sl_SI.UTF-8"\n' >> /etc/sysconfig/language
    fi
else
    mkdir -p /etc/sysconfig
    printf 'RC_LANG="sl_SI.UTF-8"\n' > /etc/sysconfig/language
fi

if [ -f /etc/sysconfig/keyboard ]; then
    if grep -q '^KEYTABLE=' /etc/sysconfig/keyboard; then
        sed -i 's/^KEYTABLE=.*/KEYTABLE="slovene"/' /etc/sysconfig/keyboard
    else
        printf 'KEYTABLE="slovene"\n' >> /etc/sysconfig/keyboard
    fi
fi

exit 0
