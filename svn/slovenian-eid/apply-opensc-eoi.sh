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
# block is appended if neither exists.  Layouts the script cannot edit
# safely (e.g. the opening brace on the next line) are reported instead
# of adding a second block that OpenSC would ignore.
#
# The begin marker carries a short hash of the fragment: an unchanged
# block (including local edits inside it) is kept, a block from an older
# version of the fragment is replaced.

set -eu

CONF="${OPENSC_CONF:-/etc/opensc.conf}"
FRAGMENT="$(dirname "$0")/opensc-eoi.conf"
BEGIN_MARKER="# slovenian-eid:begin"
END_MARKER="# slovenian-eid:end"

remove_block() {
    # write $CONF without the marked block to $1; fail (and leave $CONF
    # alone) if the markers are unbalanced, e.g. an end marker was deleted
    if ! awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" '
        index($0, begin) { if (skip) exit 1; skip = 1; next }
        index($0, end)   { if (!skip) exit 1; skip = 0; next }
        !skip            { print }
        END              { if (skip) exit 1 }
    ' "$CONF" > "$1"; then
        echo "$0: unbalanced slovenian-eid markers in $CONF; fix them manually" >&2
        exit 1
    fi
}

usage() {
    echo "usage: $0 enable|disable" >&2
    exit 2
}

[ $# -eq 1 ] || usage
[ -f "$CONF" ] || exit 0

tmp=""
base=""
trap 'rm -f "$tmp" "$base"' EXIT
trap 'exit 1' INT TERM

case "$1" in
enable)
    if [ ! -f "$FRAGMENT" ]; then
        echo "$0: missing $FRAGMENT" >&2
        exit 1
    fi
    frag_id="$(sha256sum "$FRAGMENT" | cut -c1-12)"
    if grep -qF "$BEGIN_MARKER $frag_id" "$CONF"; then
        exit 0
    fi

    tmp="$(mktemp "${CONF}.XXXXXX")"
    base="$(mktemp "${CONF}.XXXXXX")"
    # start from the file without an older block
    remove_block "$base"

    # Prefer an existing "framework pkcs15 {" line; otherwise open such a
    # block right after the first "app default {" line; otherwise append
    # a complete "app default" block.  "cat >" is used instead of "mv" to
    # preserve the original owner, mode and SELinux context.
    has() { grep -Eq "$1" "$base"; }
    fw_line='^[[:space:]]*framework[[:space:]]+pkcs15[[:space:]]*\{[[:space:]]*$'
    fw_any='^[[:space:]]*framework[[:space:]]+pkcs15([^[:alnum:]_]|$)'
    app_line='^[[:space:]]*app[[:space:]]+default[[:space:]]*\{[[:space:]]*$'
    app_any='^[[:space:]]*app[[:space:]]+default([^[:alnum:]_]|$)'
    if has "$fw_line"; then
        mode=framework
    elif has "$fw_any"; then
        mode=unknown
    elif has "$app_line"; then
        mode=app
    elif has "$app_any"; then
        mode=unknown
    else
        mode=append
    fi
    if [ "$mode" = unknown ]; then
        echo "$0: cannot parse the 'app default'/'framework pkcs15' layout of $CONF;" >&2
        echo "$0: add the contents of $FRAGMENT to its framework pkcs15 block manually" >&2
        exit 1
    fi
    awk -v begin="$BEGIN_MARKER $frag_id" -v end="$END_MARKER" -v frag="$FRAGMENT" -v mode="$mode" '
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
    ' "$base" > "$tmp"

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
    remove_block "$tmp"
    cat "$tmp" > "$CONF"
    ;;
*)
    usage
    ;;
esac
