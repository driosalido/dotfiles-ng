#!/bin/bash
# Ejecuta todas las pruebas. no-personal.sh necesita COMPANY (no se guarda en el repo).
cd "$(dirname "$0")/.."; fail=0
for t in tests/*.sh; do
  [ "$t" = tests/run-all.sh ] && continue
  if [ "$t" = tests/no-personal.sh ] && [ -z "${COMPANY:-}" ]; then echo "SKIP $t (define COMPANY)"; continue; fi
  if out=$("$t" "$PWD" 2>&1); then echo "PASS $t"; else echo "FAIL $t"; echo "$out" | sed 's/^/    /'; fail=1; fi
done
exit $fail
