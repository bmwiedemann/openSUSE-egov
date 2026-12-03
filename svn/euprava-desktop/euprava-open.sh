#!/bin/sh
# Open a URL in the user's default browser.
#
# Used by the eUprava .desktop launchers so that the package contains the
# executable it references and administrators can override the browser in
# one place.
set -eu

if [ $# -eq 0 ]; then
    echo "usage: euprava-open URL" >&2
    exit 2
fi

exec xdg-open "$@"
