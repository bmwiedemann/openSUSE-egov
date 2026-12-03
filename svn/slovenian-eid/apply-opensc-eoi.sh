#!/bin/sh
# Insert or remove the Slovenian eOI application configuration in the
# global OpenSC configuration file.
#
# OpenSC's scconf parser has no "include" directive, therefore the block
# has to be inserted into /etc/opensc.conf itself.  The block is delimited
# by markers so that it can be removed again on package removal and so
# that repeated installations stay idempotent.

set -eu

CONF="${OPENSC_CONF:-/etc/opensc.conf}"
FRAGMENT="$(dirname "$0")/opensc-eoi.conf"
BEGIN_MARKER="# slovenian-eid:begin"
END_MARKER="# slovenian-eid:end"

usage() {
    echo "usage: $0 enable|disable" >&2
    exit 2
}

[ $# -eq 1 ] || usage
[ -f "$CONF" ] || exit 0

case "$1" in
enable)
    if grep -qF "$BEGIN_MARKER" "$CONF"; then
        exit 0
    fi
    if [ ! -f "$FRAGMENT" ]; then
        echo "$0: missing $FRAGMENT" >&2
        exit 1
    fi

    tmp="$(mktemp "${CONF}.XXXXXX")"
    trap 'rm -f "$tmp"' EXIT

    # Insert the fragment directly after the opening of the first
    # "framework pkcs15 {" block.  "cat >" is used instead of "mv" to
    # preserve the original owner, mode and SELinux context.
    awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" -v frag="$FRAGMENT" '
        !done && /^[[:space:]]*framework[[:space:]]+pkcs15[[:space:]]*\{[[:space:]]*$/ {
            print
            print "\t" begin
            while ((getline line < frag) > 0) {
                print "\t" line
            }
            close(frag)
            print "\t" end
            done = 1
            next
        }
        { print }
    ' "$CONF" > "$tmp"

    if ! grep -qF "$BEGIN_MARKER" "$tmp"; then
        echo "$0: no 'framework pkcs15 {' block found in $CONF" >&2
        exit 1
    fi

    cat "$tmp" > "$CONF"
    ;;
disable)
    if ! grep -qF "$BEGIN_MARKER" "$CONF"; then
        exit 0
    fi

    tmp="$(mktemp "${CONF}.XXXXXX")"
    trap 'rm -f "$tmp"' EXIT

    awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
        index($0, begin) { skip = 1; next }
        index($0, end)   { skip = 0; next }
        !skip            { print }
    ' "$CONF" > "$tmp"

    cat "$tmp" > "$CONF"
    ;;
*)
    usage
    ;;
esac
