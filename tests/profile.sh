#!/bin/bash
# El perfil se elige en chezmoi init y las variables antiguas desaparecen.
cd "${1:-.}"; fail=0
# Config vacía: sin ella promptChoiceOnce devuelve el perfil ya guardado en esta máquina.
cfg=$(mktemp -d)/chezmoi.toml; : > "$cfg"
for p in personal work mixed; do
  out=$(chezmoi --config "$cfg" execute-template --init --promptChoice "Machine profile=$p" --promptString "Work git email=dev@example.com" < .chezmoi.toml.tmpl) || { echo "FAIL render $p"; fail=1; continue; }
  grep -q "profile = \"$p\"" <<<"$out" || { echo "FAIL profile $p"; fail=1; }
  w=false; [ $p != personal ] && w=true
  grep -qE "uses_work = $w\$" <<<"$out" || { echo "FAIL uses_work en $p"; fail=1; }
done
left=$(git grep -nE 'is_corporate|use_secrets|has_delta|has_code|DOTFILES_PERSONAL|is_personal|is_work' -- ':!tests' ':!*.md')
[ -z "$left" ] || { echo "FAIL quedan variables antiguas:"; echo "$left"; fail=1; }
# mixed: email personal, sin preguntar el de trabajo
m=$(chezmoi --config "$cfg" execute-template --init --promptChoice "Machine profile=mixed" < .chezmoi.toml.tmpl)
grep -q 'work_email' <<<"$m" && { echo "FAIL mixed pide email de trabajo"; fail=1; }
grep -q 'email = "driosalido@gmail.com"' <<<"$m" || { echo "FAIL mixed sin email personal"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
