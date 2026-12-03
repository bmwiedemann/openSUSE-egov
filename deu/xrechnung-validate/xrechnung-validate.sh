#!/bin/sh
# Validate XRechnung (UBL or CII) invoices with the KoSIT validator.
#
# usage: xrechnung-validate [validator options] invoice.xml...
#
# Reports are written to the current directory (override with -o DIR).
# Useful options: -h (also write the HTML report), -p (print report).
set -eu
CONF=/usr/share/xrechnung/validator-configuration
exec kosit-validator -s "$CONF/scenarios.xml" -r "$CONF" "$@"
