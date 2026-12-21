#!/bin/bash
# Lo que aún no está en GitHub no debe contener nada personal ni laboral.
# Uso: COMPANY=<nombre> tests/no-personal.sh [source-dir]   (el nombre no se guarda en el repo)
cd "${1:-.}"; : "${COMPANY:?define COMPANY}"; fail=0
log=$(git log -p origin/main..main)
grep -qiE -- "$COMPANY" <<<"$log" && { echo "FAIL aparece el nombre de la empresa"; fail=1; }
for p in claude-profiles.zsh plan-perfiles audit-componentes docs/superpowers; do
  grep -q -- "$p" <<<"$(git log --name-only --format= origin/main..main)" && { echo "FAIL $p en el historial sin publicar"; fail=1; }
done
[ $fail = 0 ] && echo PASS; exit $fail
