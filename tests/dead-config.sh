#!/bin/bash
# Sin configuración muerta: nada para herramientas o plataformas que ya no se usan.
cd "${1:-.}"; fail=0
chk() { local m; m=$(git grep -nE "$1" -- "${@:2}"); [ -z "$m" ] || { echo "FAIL $1:"; echo "$m"; fail=1; }; }
chk 'linuxbrew|apt-get|pacman|yum ' run_once_install-homebrew.sh.tmpl dot_config/zsh/bootstrap/homebrew.zsh.tmpl
chk 'k9s' .chezmoiexternal.toml.tmpl
chk 'FZF_CTRL_R_OPTS' dot_config
chk 'gitk' dot_config
chk '^export PATH=.*lmstudio' dot_config
chk '^# uv$' dot_zshenv
chk '^eval "\$\(/opt/homebrew/bin/brew shellenv\)"' dot_zprofile.tmpl
[ -e ROADMAP.md ] && { echo "FAIL ROADMAP.md desactualizado"; fail=1; }
for i in CLAUDE.md .superpowers/; do grep -qxF "$i" .gitignore || { echo "FAIL .gitignore sin $i"; fail=1; }; done
chk 'No prompts|Ctrl\+R.*[Ff][Zz][Ff]|[Ff][Zz][Ff].*Ctrl\+R' README.md
[ $fail = 0 ] && echo PASS; exit $fail
