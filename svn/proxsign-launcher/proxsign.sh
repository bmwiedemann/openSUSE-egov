#!/bin/sh
# Launcher for the proprietary SETCCE proXSign component.
#
# This script is free software (MIT).  It does not contain or redistribute
# proXSign; on first use it downloads the official AppImage from SETCCE and
# verifies its SHA-256 checksum.  proXSign itself is proprietary and its
# licence must be obtained from SETCCE / SI-TRUST.

set -eu

# version and checksum are filled in from proxsign-launcher.spec at build time
PROXSIGN_VERSION="@VERSION@"
PROXSIGN_URL="${PROXSIGN_URL:-https://public.setcce.si/proxsign/update/linux/SETCCE_proXSign-${PROXSIGN_VERSION}-x86_64.AppImage}"
PROXSIGN_SHA256="${PROXSIGN_SHA256:-@SHA256@}"

DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/proxsign"
# versioned, so that an updated launcher downloads the new version
APPIMAGE="$DATA_DIR/SETCCE_proXSign-${PROXSIGN_VERSION}-x86_64.AppImage"

usage() {
    cat <<EOF
Usage: proxsign [--accept-license]

Start SETCCE proXSign ${PROXSIGN_VERSION} from $APPIMAGE.
If the AppImage is not present yet, it is downloaded from
$PROXSIGN_URL
and verified against SHA-256 $PROXSIGN_SHA256.

proXSign is proprietary software.  Possession or use without a licence is
illegal.  Public administration users are usually covered by the licence
held by the Ministry of Public Administration; other users can obtain
proXSign from SI-TRUST (https://www.si-trust.gov.si/).

Options:
  --accept-license   Do not ask for confirmation before the first download.
  -h, --help         Show this help.

Environment:
  PROXSIGN_ACCEPT_LICENSE=1   Same as --accept-license.
  PROXSIGN_URL                Override the download URL (not recommended).
  PROXSIGN_SHA256             Override the expected SHA-256 checksum.
EOF
}

case "${1:-}" in
-h | --help)
    usage
    exit 0
    ;;
esac

accept=0
if [ "${PROXSIGN_ACCEPT_LICENSE:-0}" = "1" ]; then
    accept=1
fi
# consume --accept-license, pass all other arguments on to proXSign
for arg in "$@"; do
    shift
    if [ "$arg" = "--accept-license" ]; then
        accept=1
    else
        set -- "$@" "$arg"
    fi
done

if [ ! -x "$APPIMAGE" ]; then
    cat >&2 <<EOF
SETCCE proXSign is proprietary software by SETCCE d.o.o.

This launcher will download the official AppImage (about 40 MiB) from
  $PROXSIGN_URL
and verify it against
  SHA-256 $PROXSIGN_SHA256

Possession or use of proXSign without a licence is illegal.  Employees of
Slovenian public administration bodies are normally covered by the licence
held by the Ministry of Public Administration.  Other users can obtain
proXSign from SI-TRUST: https://www.si-trust.gov.si/

EOF

    if [ "$accept" -ne 1 ]; then
        if [ -t 0 ]; then
            printf 'Type "yes" to accept and download proXSign: '
            answer=""
            read -r answer || exit 1
            if [ "$answer" != "yes" ]; then
                echo "Aborted." >&2
                exit 1
            fi
        elif command -v zenity >/dev/null 2>&1; then
            zenity --question --width=520 --title="SETCCE proXSign" \
                --text="proXSign is proprietary software and requires a licence.\n\nDownload the official AppImage from SETCCE now?" ||
                exit 1
        else
            echo 'Re-run with "--accept-license" to download proXSign.' >&2
            exit 1
        fi
    fi

    mkdir -p "$DATA_DIR"
    tmp="$APPIMAGE.part"
    echo "Downloading proXSign $PROXSIGN_VERSION ..." >&2
    if ! curl -fL --progress-bar -o "$tmp" "$PROXSIGN_URL"; then
        rm -f "$tmp"
        echo "Download failed." >&2
        exit 1
    fi
    if ! printf '%s  %s\n' "$PROXSIGN_SHA256" "$tmp" | sha256sum -c - >/dev/null 2>&1; then
        rm -f "$tmp"
        cat >&2 <<EOF
Checksum verification failed; refusing to run the download.
The file at the versioned URL is not the one this launcher was made
for.  After checking the file yourself, you can run with
PROXSIGN_SHA256=<checksum of the AppImage>.
EOF
        exit 1
    fi
    chmod 0755 "$tmp"
    mv "$tmp" "$APPIMAGE"
    # remove AppImages of other versions (and the unversioned file of older launchers)
    for old in "$DATA_DIR"/SETCCE_proXSign-*.AppImage; do
        if [ -f "$old" ] && [ "$old" != "$APPIMAGE" ]; then
            rm -f "$old"
        fi
    done
fi

exec "$APPIMAGE" "$@"
