#!/bin/bash
# El perfil se elige en chezmoi init y las variables antiguas desaparecen.
cd "${1:-.}"; fail=0
# Config vacía: sin ella promptChoiceOnce devuelve el perfil ya guardado en esta máquina.
cfg=$(mktemp -d)/chezmoi.toml; : > "$cfg"
for p in personal work; do
  out=$(chezmoi --config "$cfg" execute-template --init --promptChoice "Machine profile=$p" < .chezmoi.toml.tmpl) || { echo "FAIL render $p"; fail=1; continue; }
  grep -q "profile = \"$p\"" <<<"$out" || { echo "FAIL profile $p"; fail=1; }
  w=false; [ $p = work ] && w=true
  grep -qE "is_work = $w\$" <<<"$out" || { echo "FAIL is_work en $p"; fail=1; }
done
left=$(git grep -nE 'is_corporate|use_secrets|has_delta|has_code|DOTFILES_PERSONAL' -- ':!tests' ':!*.md')
[ -z "$left" ] || { echo "FAIL quedan variables antiguas:"; echo "$left"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
