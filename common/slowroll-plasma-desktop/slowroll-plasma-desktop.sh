# Sourced by startplasma: put the Slowroll Classic defaults in front of
# /etc/xdg, so they override openSUSE's Plasma defaults for new users
# without replacing files of other packages.
case ":${XDG_CONFIG_DIRS:-/etc/xdg}:" in
*:/usr/share/slowroll-plasma-desktop/xdg:*) ;;
*) export XDG_CONFIG_DIRS="/usr/share/slowroll-plasma-desktop/xdg:${XDG_CONFIG_DIRS:-/etc/xdg}" ;;
esac
