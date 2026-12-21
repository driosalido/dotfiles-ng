#!/bin/bash
# El script de Homebrew debe depender del contenido del Brewfile (run_onchange).
cd "${1:-.}"; grep -q 'include "dot_config/homebrew/Brewfile.tmpl" | sha256sum' run_onchange_install-packages.sh.tmpl \
  && chezmoi execute-template < run_onchange_install-packages.sh.tmpl | grep -qE '^# Brewfile hash: [0-9a-f]{64}$' \
  && echo PASS || { echo "FAIL el script no incluye el hash del Brewfile"; exit 1; }
