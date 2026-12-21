#!/bin/bash
# Aviso de capa privada: .chezmoiignore lo oculta salvo con perfil work/mixed y sin capa.
src=$(cd "${1:-.}" && pwd); fail=0; h=$(mktemp -d)
[ -f "$src/run_after_work-layer-reminder.sh.tmpl" ] || { echo "FAIL falta el script"; exit 1; }
ign() { HOME="$h" chezmoi --source "$src" --config "$h/none.toml" execute-template --override-data "$1" < "$src/.chezmoiignore" | grep -cx 'work-layer-reminder.sh'; }
[ "$(ign '{"uses_work":false}')" = 1 ] || { echo "FAIL personal no lo oculta"; fail=1; }
[ "$(ign '{"uses_work":true}')" = 0 ] || { echo "FAIL work/mixed sin capa lo oculta"; fail=1; }
mkdir -p "$h/.config/chezmoi-work"; : > "$h/.config/chezmoi-work/chezmoi.toml"
[ "$(ign '{"uses_work":true}')" = 1 ] || { echo "FAIL con la capa aplicada no lo oculta"; fail=1; }
s=$(HOME="$h" chezmoi --source "$src" --config "$h/none.toml" execute-template --override-data '{"profile":"work"}' < "$src/run_after_work-layer-reminder.sh.tmpl")
grep -q 'dotfiles-private' <<<"$s" && bash -n <<<"$s" || { echo "FAIL texto del aviso"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
