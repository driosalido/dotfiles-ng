#!/bin/bash
# Una capa de paquetes con el nombre del perfil (p. ej. packages.work desde el repo privado)
# se suma a base sin que el repo público la conozca.
cd "${1:-.}"; fail=0; c=$(mktemp -d)/c.toml
printf '[data]\n    profile = "work"\n    is_personal = false\n    is_work = true\n[[data.packages.work]]\n    brew = "zzz-work-tool"\n    dnf = "zzz-work-tool"\n' > "$c"
r() { chezmoi --config "$c" execute-template --override-data "$1" < "$2"; }
r '{"is_macos":true,"is_linux":false}' dot_config/homebrew/Brewfile.tmpl | grep -q '^brew "zzz-work-tool"' || { echo "FAIL Brewfile ignora packages.work"; fail=1; }
r '{"is_macos":true,"is_linux":false}' dot_config/homebrew/Brewfile.tmpl | grep -q '^brew "git"' || { echo "FAIL Brewfile pierde base"; fail=1; }
r '{"is_macos":false,"is_linux":true}' run_onchange_install-packages-fedora.sh.tmpl | grep -qx '    zzz-work-tool' || { echo "FAIL Fedora ignora packages.work"; fail=1; }
r '{"is_macos":true,"is_linux":false,"profile":"personal","is_personal":true,"is_work":false}' dot_config/homebrew/Brewfile.tmpl | grep -q 'zzz-work-tool' && { echo "FAIL packages.work en perfil personal"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
