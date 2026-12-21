#!/bin/bash
# Aviso de capa privada: en cualquier perfil mientras falte la capa; oculto cuando está aplicada.
src=$(cd "${1:-.}" && pwd); fail=0; h=$(mktemp -d)
[ -f "$src/run_after_private-layer-reminder.sh.tmpl" ] || { echo "FAIL falta el script"; exit 1; }
ign() { HOME="$h" chezmoi --source "$src" --config "$h/none.toml" execute-template --override-data "$1" < "$src/.chezmoiignore" | grep -cx 'private-layer-reminder.sh'; }
for d in '{"uses_work":false}' '{"uses_work":true}'; do
  [ "$(ign "$d")" = 0 ] || { echo "FAIL sin capa lo oculta ($d)"; fail=1; }; done
mkdir -p "$h/.config/chezmoi-private"; : > "$h/.config/chezmoi-private/chezmoi.toml"
[ "$(ign '{"uses_work":false}')" = 1 ] || { echo "FAIL con la capa aplicada no lo oculta"; fail=1; }
s=$(HOME="$h" chezmoi --source "$src" --config "$h/none.toml" execute-template --override-data '{"profile":"personal"}' < "$src/run_after_private-layer-reminder.sh.tmpl")
grep -q 'dotfiles-private' <<<"$s" && bash -n <<<"$s" || { echo "FAIL texto del aviso"; fail=1; }
git -C "$src" grep -q 'chezmoi-work' -- ':!tests/private-reminder.sh' && { echo "FAIL queda chezmoi-work"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
