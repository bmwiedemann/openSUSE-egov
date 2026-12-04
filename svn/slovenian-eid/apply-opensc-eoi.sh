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
# marker lines: only whitespace before the marker (the markers contain no
# ERE metacharacters); the begin marker may be followed by the hash
BEGIN_RE="^[[:space:]]*$BEGIN_MARKER([[:space:]]|\$)"
END_RE="^[[:space:]]*$END_MARKER[[:space:]]*\$"

check_markers() {
    # read-only pass: refuse unbalanced or nested markers, e.g. after an
    # end marker line was deleted
    if ! awk -v begin="$BEGIN_RE" -v end="$END_RE" '
        $0 ~ begin { if (skip) exit 1; skip = 1; next }
        $0 ~ end   { if (!skip) exit 1; skip = 0; next }
        END        { if (skip) exit 1 }
    ' "$CONF"; then
        echo "$0: unbalanced slovenian-eid markers in $CONF; fix them manually" >&2
        exit 1
    fi
}

remove_block() {
    # write $CONF without the marked block to $1 (markers are balanced)
    awk -v begin="$BEGIN_RE" -v end="$END_RE" '
        $0 ~ begin { skip = 1; next }
        $0 ~ end   { skip = 0; next }
        !skip      { print }
    ' "$CONF" > "$1"
}

replace_conf() {
    # atomically replace the configuration with $tmp, keeping owner, mode
    # and SELinux context; a failed write never leaves a truncated file
    chown --reference="$target" "$tmp" 2>/dev/null || :
    chmod --reference="$target" "$tmp"
    if command -v chcon >/dev/null 2>&1; then
        chcon --reference="$target" "$tmp" 2>/dev/null || :
    fi
    mv -f "$tmp" "$target"
    tmp=""
}

usage() {
    echo "usage: $0 enable|disable" >&2
    exit 2
}

[ $# -eq 1 ] || usage
[ -f "$CONF" ] || exit 0
# write through a symlinked configuration file, keeping the link
target="$(readlink -f "$CONF")"

tmp=""
base=""
trap 'rm -f "$tmp" "$base"' EXIT
trap 'exit 1' HUP INT TERM

case "$1" in
enable)
    if [ ! -f "$FRAGMENT" ]; then
        echo "$0: missing $FRAGMENT" >&2
        exit 1
    fi
    frag_id="$(sha256sum "$FRAGMENT" | cut -c1-12)"
    check_markers
    if grep -Eq "^[[:space:]]*$BEGIN_MARKER $frag_id[[:space:]]*\$" "$CONF"; then
        exit 0
    fi

    tmp="$(mktemp "${target}.XXXXXX")"
    base="$(mktemp "${target}.XXXXXX")"
    # start from the file without an older block
    remove_block "$base"

    # Prefer an existing "framework pkcs15 {" line; otherwise open such a
    # block right after the first "app default {" line; otherwise append
    # a complete "app default" block.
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

    if ! grep -Eq "$BEGIN_RE" "$tmp"; then
        echo "$0: could not add the eOI configuration to $CONF" >&2
        exit 1
    fi

    replace_conf
    ;;
disable)
    if ! grep -Eq "$BEGIN_RE" "$CONF"; then
        exit 0
    fi
    check_markers

    tmp="$(mktemp "${target}.XXXXXX")"
    remove_block "$tmp"
    replace_conf
    ;;
*)
    usage
    ;;
esac
