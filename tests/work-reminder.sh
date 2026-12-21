#!/bin/bash
# Perfil work sin la capa privada: el apply lo recuerda. En personal, silencio.
cd "${1:-.}"; fail=0; f=run_after_work-layer-reminder.sh.tmpl
[ -f "$f" ] || { echo "FAIL falta $f"; exit 1; }
h=$(mktemp -d)
for p in personal work mixed; do
  s=$(chezmoi execute-template --override-data "{\"profile\":\"$p\",\"uses_work\":$([ $p != personal ] && echo true || echo false)}" < "$f") || { echo "FAIL render $p"; fail=1; continue; }
  out=$(HOME="$h" bash -c "$s" 2>&1) || { echo "FAIL el script falla ($p)"; fail=1; }
  if [ $p != personal ]; then grep -q 'dotfiles-private' <<<"$out" || { echo "FAIL work sin aviso"; fail=1; }
  else [ -z "$out" ] || { echo "FAIL personal avisa: $out"; fail=1; }; fi
done
mkdir -p "$h/.config/chezmoi-work"; : > "$h/.config/chezmoi-work/chezmoi.toml"
out=$(HOME="$h" bash -c "$(chezmoi execute-template --override-data '{"profile":"work","uses_work":true}' < "$f")" 2>&1)
[ -z "$out" ] || { echo "FAIL avisa aunque la capa privada existe"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
