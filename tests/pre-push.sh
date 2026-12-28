#!/bin/bash
# Hook pre-push de este repo: bloquea commits con palabras vetadas (lista en
# ~/.config/dotfiles/blocklist, o DOTFILES_BLOCKLIST en las pruebas) o con secretos, y deja pasar lo limpio.
src=$(cd "${1:-.}" && pwd); fail=0; t=$(mktemp -d)
[ -f "$src/scripts/pre-push" ] || { echo "FAIL falta scripts/pre-push"; exit 1; }
git init -q --bare "$t/remote.git"; git init -q "$t/w"; cd "$t/w"
git remote add origin "$t/remote.git"; mkdir -p .git/hooks; /bin/cp "$src/scripts/pre-push" .git/hooks/pre-push; chmod +x .git/hooks/pre-push
g() { git -c core.hooksPath=.git/hooks "$@"; }
echo ok > a; git add a; git commit -qm init
DOTFILES_BLOCKLIST="Zorgcorp" g push -q origin HEAD:main 2>/dev/null || { echo "FAIL bloquea un push limpio"; fail=1; }
echo "deploy to zorgcorp prod" > b; git add b; git commit -qm b
DOTFILES_BLOCKLIST="Zorgcorp" g push -q origin HEAD:main 2>/dev/null && { echo "FAIL deja pasar una palabra vetada"; fail=1; }
# Lista del fichero: una palabra por línea; las líneas vacías no cuentan. Sin fichero, no se sube.
mkdir -p "$t/h/.config/dotfiles"; printf 'Otracosa\n\nZorgcorp\n' > "$t/h/.config/dotfiles/blocklist"
fp() { env -u DOTFILES_BLOCKLIST HOME="$t/h" git -c core.hooksPath=.git/hooks push -q origin "$1" 2>/dev/null; }
fp HEAD:main && { echo "FAIL el fichero no veta la palabra"; fail=1; }
echo limpio > d; git checkout -q HEAD~1; git add d; git commit -qm d
fp HEAD:refs/heads/limpio || { echo "FAIL con el fichero bloquea un push limpio"; fail=1; }
rm "$t/h/.config/dotfiles/blocklist"; fp HEAD:refs/heads/sinlista && { echo "FAIL sube sin lista"; fail=1; }
git checkout -q -; git reset -q --hard HEAD~1; # Clave falsa construida al ejecutar, para que gitleaks no la encuentre en este repo
k1=AKIA; k2=Z3MSJV4WWXQ4ABCD; printf 'aws_access_key_id = %s%s\n' "$k1" "$k2" > c; git add c; git commit -qm c
DOTFILES_BLOCKLIST="Zorgcorp" g push -q origin HEAD:main 2>/dev/null && { echo "FAIL deja pasar un secreto"; fail=1; }
git reset -q --hard HEAD~1
[ $fail = 0 ] && echo PASS; exit $fail
