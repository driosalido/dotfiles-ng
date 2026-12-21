#!/bin/bash
# Primer apply en un Mac limpio: las plantillas no pueden depender de lo que haya
# instalado en ese momento (Homebrew aún no existe), y el perfil work pide su email.
cd "${1:-.}"; fail=0; cz=$(command -v chezmoi)
left=$(git grep -n 'lookPath' -- ':!tests'); [ -z "$left" ] || { echo "FAIL lookPath:"; echo "$left"; fail=1; }
cfg=$(mktemp -d)/chezmoi.toml; : > "$cfg"
w=$(PATH=/usr/bin:/bin "$cz" --config "$cfg" execute-template --init --promptChoice "Machine profile=work" --promptString "Work git email=dev@example.com" < .chezmoi.toml.tmpl) || { echo "FAIL render work"; exit 1; }
grep -q 'email = "dev@example.com"' <<<"$w" || { echo "FAIL email de trabajo"; fail=1; }
grep -q 'command = "delta"' <<<"$w" || { echo "FAIL diff no es delta"; fail=1; }
grep -q 'command = "nvim"' <<<"$w" || { echo "FAIL editor no es nvim"; fail=1; }
p=$(PATH=/usr/bin:/bin "$cz" --config "$cfg" execute-template --init --promptChoice "Machine profile=personal" < .chezmoi.toml.tmpl) || { echo "FAIL render personal"; exit 1; }
grep -q 'work_email' <<<"$p" && { echo "FAIL personal pide email de trabajo"; fail=1; }
g=$(PATH=/usr/bin:/bin "$cz" execute-template < dot_config/git/config.tmpl)
grep -q 'editor = nvim' <<<"$g" || { echo "FAIL git editor"; fail=1; }
grep -q 'pager = delta' <<<"$g" || { echo "FAIL git sin delta"; fail=1; }
grep -A2 '^\[credential "https://github.com"\]' <<<"$g" | grep -q 'helper = !/opt/homebrew/bin/gh auth git-credential' || { echo "FAIL git sin el helper de gh para GitHub"; fail=1; }
gl=$(PATH=/usr/bin:/bin "$cz" execute-template --override-data '{"is_macos":false,"is_linux":true}' < dot_config/git/config.tmpl)
grep -q 'helper = !/usr/bin/gh auth git-credential' <<<"$gl" || { echo "FAIL helper de gh en Linux"; fail=1; }
tail -3 <<<"$g" | grep -q 'path = ~/.config/git/config.local' || { echo "FAIL falta include de config.local al final"; fail=1; }
k=$(PATH=/usr/bin:/bin "$cz" execute-template < dot_config/zsh/ui/kubectl.zsh.tmpl)
[ "$(wc -c <<<"$k")" -gt 1000 ] || { echo "FAIL kubectl.zsh vacío sin kubectl"; fail=1; }
sc=$(mktemp); "$cz" execute-template < dot_config/starship.toml.tmpl > "$sc"
h=$(STARSHIP_CONFIG="$sc" starship module hostname 2>/dev/null)
grep -q "$(hostname | cut -d. -f1)" <<<"$h" || { echo "FAIL el prompt no muestra la máquina fuera de SSH"; fail=1; }
hs=$(SSH_CONNECTION="1 2 3 4" STARSHIP_CONFIG="$sc" starship module hostname 2>/dev/null)
grep -q '󰣀' <<<"$hs" || { echo "FAIL el prompt no marca las sesiones SSH"; fail=1; }
rm -f "$sc"
[ $fail = 0 ] && echo PASS; exit $fail
