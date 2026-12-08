# Sourced by startplasma: put the Slowroll Classic defaults in front of
# /etc/xdg, so they override openSUSE's Plasma defaults without replacing
# files of other packages.
case ":${XDG_CONFIG_DIRS:-/etc/xdg}:" in
*:/usr/share/slowroll-plasma-desktop/xdg:*) ;;
*) export XDG_CONFIG_DIRS="/usr/share/slowroll-plasma-desktop/xdg:${XDG_CONFIG_DIRS:-/etc/xdg}" ;;
esac
# startplasma exported XCURSOR_THEME from kcminputrc before this script
# ran; use the Fluent cursors unless the user picked a cursor theme
if ! grep -qs '^cursorTheme=' "${XDG_CONFIG_HOME:-$HOME/.config}/kcminputrc"; then
    export XCURSOR_THEME=Fluent-cursors
fi
