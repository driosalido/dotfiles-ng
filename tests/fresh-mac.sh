#!/bin/bash
# Mac recién instalado: el script de paquetes encuentra brew aunque no esté en el PATH
# y no depende de has_brew calculado en chezmoi init.
cd "${1:-.}"; fail=0; t=$(mktemp -d)
r() { chezmoi execute-template --override-data '{"is_macos":true,"is_linux":false}' < "$1"; }
r run_onchange_install-packages.sh.tmpl > "$t/s.sh" || { echo "FAIL render script"; exit 1; }
bash -n "$t/s.sh" || { echo "FAIL sintaxis"; fail=1; }
mkdir -p "$t/bin" "$t/home/.config/homebrew"; : > "$t/home/.config/homebrew/Brewfile"
printf '#!/bin/bash\n[ "$1" = shellenv ] && { echo "export PATH=%s:\\$PATH"; exit 0; }\necho "$@" >> %s\n' "$t/bin" "$t/calls" > "$t/bin/brew"; chmod +x "$t/bin/brew"
env -i HOME="$t/home" PATH=/usr/bin:/bin BREW_CANDIDATES="$t/bin/brew" bash "$t/s.sh" > "$t/out" 2>&1 || { echo "FAIL el script falla:"; cat "$t/out"; fail=1; }
grep -q "^bundle --file=$t/home/.config/homebrew/Brewfile" "$t/calls" 2>/dev/null || { echo "FAIL no llama a brew bundle"; fail=1; }
env -i HOME="$t/home" PATH=/usr/bin:/bin BREW_CANDIDATES="$t/nope" bash "$t/s.sh" > /dev/null 2>&1 && { echo "FAIL sin brew debería fallar"; fail=1; }
r dot_config/zsh/ui/zoxide.zsh.tmpl | grep -q 'zoxide init zsh' || { echo "FAIL zoxide sin init"; fail=1; }
git grep -q 'has_brew' -- ':!tests' && { echo "FAIL queda has_brew"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
