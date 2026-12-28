#!/bin/bash
# chezmoi instala scripts/pre-push en .git/hooks de este repo, y lo reinstala si cambia.
cd "${1:-.}"; fail=0; f=run_onchange_after_install-repo-hook.sh.tmpl
[ -f "$f" ] || { echo "FAIL falta $f"; exit 1; }
s=$(chezmoi execute-template < "$f"); bash -n <<<"$s" || fail=1
grep -q 'pre-push hash: [0-9a-f]\{64\}' <<<"$s" || { echo "FAIL sin hash de scripts/pre-push"; fail=1; }
grep -q '\.git/hooks"$' <<<"$s" && grep -q 'hooks/pre-push"' <<<"$s" || { echo "FAIL no instala en .git/hooks"; fail=1; }
grep -qx 'scripts/' .chezmoiignore || { echo "FAIL scripts/ no ignorado"; fail=1; }
# no-personal.sh y run-all toman la lista del mismo fichero que el hook si no hay COMPANY
grep -q 'dotfiles/blocklist' tests/run-all.sh || { echo "FAIL run-all no lee la lista"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
