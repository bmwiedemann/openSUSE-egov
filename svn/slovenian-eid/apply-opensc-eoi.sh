#!/bin/sh
# Insert or remove the Slovenian eOI application configuration in the
# global OpenSC configuration file.
#
# OpenSC's scconf parser has no "include" directive, therefore the block
# has to be inserted into /etc/opensc.conf itself.  Everything that is
# added is delimited by markers, so it can be removed again on package
# removal and repeated runs stay idempotent.
#
# The fragment belongs into "app default { framework pkcs15 { ... } }".
# openSUSE's opensc.conf has only an "app default" block, the upstream
# example also has "framework pkcs15"; both are handled, and a complete
# block is appended if neither exists.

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

    # Prefer an existing "framework pkcs15 {" line; otherwise open such a
    # block right after the first "app default {" line; otherwise append
    # a complete "app default" block.  "cat >" is used instead of "mv" to
    # preserve the original owner, mode and SELinux context.
    if grep -Eq '^[[:space:]]*framework[[:space:]]+pkcs15[[:space:]]*\{[[:space:]]*$' "$CONF"; then
        mode=framework
    elif grep -Eq '^[[:space:]]*app[[:space:]]+default[[:space:]]*\{[[:space:]]*$' "$CONF"; then
        mode=app
    else
        mode=append
    fi
    awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" -v frag="$FRAGMENT" -v mode="$mode" '
        function fragment(indent,   line) {
            while ((getline line < frag) > 0) {
                print indent line
            }
            close(frag)
        }
        !done && mode == "framework" &&
        /^[[:space:]]*framework[[:space:]]+pkcs15[[:space:]]*\{[[:space:]]*$/ {
            print
            print "\t" begin
            fragment("\t")
            print "\t" end
            done = 1
            next
        }
        !done && mode == "app" &&
        /^[[:space:]]*app[[:space:]]+default[[:space:]]*\{[[:space:]]*$/ {
            print
            print "\t" begin
            print "\tframework pkcs15 {"
            fragment("\t\t")
            print "\t}"
            print "\t" end
            done = 1
            next
        }
        { print }
        END {
            if (mode == "append") {
                print begin
                print "app default {"
                print "\tframework pkcs15 {"
                fragment("\t\t")
                print "\t}"
                print "}"
                print end
            }
        }
    ' "$CONF" > "$tmp"

    if ! grep -qF "$BEGIN_MARKER" "$tmp"; then
        echo "$0: could not add the eOI configuration to $CONF" >&2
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
