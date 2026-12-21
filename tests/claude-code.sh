#!/bin/bash
# Claude Code con su instalador nativo (se actualiza solo), en macOS y Linux, solo si falta.
cd "${1:-.}"; fail=0; f=run_once_install-claude-code.sh.tmpl
[ -f "$f" ] || { echo "FAIL falta $f"; exit 1; }
for os in '"is_macos":true,"is_linux":false' '"is_macos":false,"is_linux":true'; do
  s=$(chezmoi execute-template --override-data "{$os}" < "$f") || { echo "FAIL render"; fail=1; continue; }
  bash -n <<<"$s" || { echo "FAIL sintaxis"; fail=1; }
  grep -q 'https://claude.ai/install.sh' <<<"$s" || { echo "FAIL sin instalador nativo"; fail=1; }
done
# Con claude ya presente no hace nada
h=$(mktemp -d); mkdir -p "$h/.local/bin"; printf '#!/bin/sh\n' > "$h/.local/bin/claude"; chmod +x "$h/.local/bin/claude"
out=$(env -i HOME="$h" PATH=/usr/bin:/bin bash -c "$(chezmoi execute-template < "$f")" 2>&1)
grep -q 'already installed' <<<"$out" || { echo "FAIL no detecta claude instalado: $out"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
