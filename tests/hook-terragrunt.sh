#!/bin/bash
# pre-commit: el formato de Terragrunt solo se comprueba en repos de Terragrunt, y el
# error real se muestra. terragrunt falso que siempre falla.
src=$(cd "${1:-.}" && pwd); fail=0; t=$(mktemp -d); mkdir "$t/bin"
printf '#!/bin/sh\necho "FAKE: main.hcl not formatted"; exit 1\n' > "$t/bin/terragrunt"; chmod +x "$t/bin/terragrunt"
hooks="$t/hooks"; mkdir "$hooks"
for f in pre-commit _chain; do chezmoi execute-template < "$src/dot_config/git/hooks/executable_$f"* > "$hooks/$f" 2>/dev/null || /bin/cp "$src/dot_config/git/hooks/executable_$f" "$hooks/$f"; chmod +x "$hooks/$f"; done
run() { (cd "$1" && PATH="$t/bin:$PATH" git -c core.hooksPath="$hooks" commit -qm x 2>&1); }
# Repo con un .hcl de Packer: no es Terragrunt
r="$t/packer"; git init -q "$r"; echo 'source "x" "y" {}' > "$r/build.pkr.hcl"; git -C "$r" add .
out=$(run "$r") || { echo "FAIL bloquea un repo sin Terragrunt: $out"; fail=1; }
# Repo de Terragrunt: bloquea y muestra el error de terragrunt
r="$t/tg"; git init -q "$r"; echo 'x=1' > "$r/terragrunt.hcl"; git -C "$r" add .
out=$(run "$r") && { echo "FAIL no bloquea en repo Terragrunt"; fail=1; }
grep -q 'FAKE: main.hcl not formatted' <<<"$out" || { echo "FAIL oculta el error real: $out"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
