#!/bin/bash
# Node LTS como versión por defecto de fnm, solo si aún no hay ninguna. fnm falso.
src=$(cd "${1:-.}" && pwd); fail=0; f="$src/run_onchange_after_install-node.sh"
[ -f "$f" ] || { echo "FAIL falta $f"; exit 1; }
bash -n "$f" || fail=1
t=$(mktemp -d); mkdir "$t/bin"
mkfnm() { printf '#!/bin/sh\necho "$@" >> %s/calls\n[ "$1" = list ] && printf "%%s\\n" %s\nexit 0\n' "$t" "$1" > "$t/bin/fnm"; chmod +x "$t/bin/fnm"; }
run() { : > "$t/calls"; env -i HOME="$t" PATH="$t/bin:/usr/bin:/bin" BREW_CANDIDATES=/nonexistent bash "$f" > /dev/null 2>&1; }
mkfnm "'* system'"; run || { echo "FAIL el script falla sin default"; fail=1; }
grep -qx 'install --lts' "$t/calls" && grep -qx 'default lts-latest' "$t/calls" || { echo "FAIL no instala LTS como default: $(cat "$t/calls")"; fail=1; }
mkfnm "'* v24.1.0 default' '* system'"; run
grep -q '^install' "$t/calls" && { echo "FAIL reinstala aunque ya hay default"; fail=1; }
rm "$t/bin/fnm"; run || { echo "FAIL falla sin fnm"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
