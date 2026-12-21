#!/bin/bash
# El script de Homebrew debe depender del Brewfile renderizado (run_onchange):
# cambiar el perfil o la plataforma tiene que cambiar el hash.
cd "${1:-.}"; s=run_onchange_install-packages.sh.tmpl
h() { chezmoi execute-template --override-data "$1" < "$s" | sed -n 's/^# Brewfile hash: //p'; }
a=$(h '{"profile":"personal","is_personal":true}'); b=$(h '{"profile":"work","is_personal":false}')
[[ $a =~ ^[0-9a-f]{64}$ ]] || { echo "FAIL el script no incluye el hash del Brewfile"; exit 1; }
[[ $a != "$b" ]] || { echo "FAIL el hash no cambia con el perfil"; exit 1; }
echo PASS
