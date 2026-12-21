#!/bin/bash
# Node LTS as fnm's default version, only if there is no default yet. Without it, fnm's
# use-on-cd hook (recursive) asks to install "default" on every cd. Runs after the
# packages, so fnm is already there; skips quietly where fnm is not installed (Fedora).
set -euo pipefail
for b in ${BREW_CANDIDATES:-/opt/homebrew/bin/brew /usr/local/bin/brew}; do
    [ -x "$b" ] && { eval "$("$b" shellenv)"; break; }
done
command -v fnm >/dev/null 2>&1 || { echo "→ fnm not installed: skipping Node"; exit 0; }
if grep -q " default" <<<"$(fnm list)"; then
    echo "✓ Node default already set"
    exit 0
fi
echo "→ Installing Node LTS as the default version (fnm)"
fnm install --lts
fnm default lts-latest
