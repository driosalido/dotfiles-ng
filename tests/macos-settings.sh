#!/bin/bash
# Ajustes de macOS: sin bloques muertos ni que rebajen la seguridad; Dock como se usa de verdad.
cd "${1:-.}"; fail=0; s=$(chezmoi execute-template --override-data '{"is_macos":true,"is_linux":false}' < run_once_macos-settings.sh.tmpl) || { echo "FAIL render"; exit 1; }
bash -n <<<"$s" || { echo "FAIL sintaxis"; fail=1; }
for k in com.apple.Safari LSQuarantine com.apple.terminal com.apple.print.PrintingPrefs; do
  grep -q "$k" <<<"$s" && { echo "FAIL sigue $k"; fail=1; }
done
grep -q 'com.apple.dock autohide -bool false' <<<"$s" || { echo "FAIL Dock autohide debería ser false"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
