#!/bin/bash
# Prueba del Brewfile de la fase 1. Uso: test_brewfile.sh <source-dir>
set -u; cd "$1"; f=dot_config/homebrew/Brewfile.tmpl; out=$(mktemp); fail=0
chezmoi execute-template < "$f" > "$out" || { echo "FAIL render"; exit 1; }
for p in lazygit gitleaks uv tree kubernetes-cli; do grep -q "^brew \"$p\"" "$out" || { echo "FAIL falta $p"; fail=1; }; done
for p in shellcheck peco; do grep -q "^brew \"$p\"" "$out" && { echo "FAIL sobra $p"; fail=1; }; done
grep -q 'is_corporate' "$f" && { echo "FAIL bloque is_corporate"; fail=1; }
for c in zoom microsoft-teams; do grep -q "cask \"$c\"" "$f" && { echo "FAIL sobra $c"; fail=1; }; done
[ "$(grep -c '^cask "slack"' "$out")" -le 1 ] || { echo "FAIL slack duplicado"; fail=1; }
brew bundle list --file="$out" --all >/dev/null 2>&1 || { echo "FAIL brew bundle no lo entiende"; fail=1; }
# Rama no personal: debe renderizar sin errores
chezmoi execute-template --override-data '{"profile":"work","is_personal":false,"is_work":true}' < "$f" > /dev/null || { echo "FAIL render no-personal"; fail=1; }
chezmoi execute-template --override-data '{"is_macos":false,"is_linux":true}' < "$f" | grep -q '^cask ' && { echo "FAIL cask en Linux"; fail=1; }
/bin/rm -f "$out"; [ $fail = 0 ] && echo PASS; exit $fail
