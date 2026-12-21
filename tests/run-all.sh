#!/bin/bash
# Ejecuta todas las pruebas. no-personal.sh necesita COMPANY (no se guarda en el repo).
cd "$(dirname "$0")/.."; fail=0
# La lista vetada vive en el Llavero (la misma que usa el hook pre-push)
: "${COMPANY:=$(security find-generic-password -s dotfiles-blocklist -w 2>/dev/null)}"; export COMPANY
for t in tests/*.sh; do
  [ "$t" = tests/run-all.sh ] && continue
  if [ "$t" = tests/no-personal.sh ] && [ -z "${COMPANY:-}" ]; then echo "SKIP $t (define COMPANY o el ítem dotfiles-blocklist del Llavero)"; continue; fi
  if out=$("$t" "$PWD" 2>&1); then echo "PASS $t"; else echo "FAIL $t"; echo "$out" | sed 's/^/    /'; fail=1; fi
done
exit $fail
