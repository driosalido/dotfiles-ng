#!/bin/bash
# Un directorio de módulos vacío (p. ej. ~/.config/zsh/local) no debe cortar la carga del zshrc.
cd "${1:-.}"; x=$(mktemp -d)
mkdir -p "$x/zsh/local" "$x/zsh/late"; echo 'echo LATE_LOADED' > "$x/zsh/late/z.zsh"
chezmoi execute-template < dot_config/zsh/zshrc.tmpl > "$x/zsh/zshrc"
out=$(XDG_CONFIG_HOME="$x" zsh -f -c "source '$x/zsh/zshrc'" 2>&1)
grep -q LATE_LOADED <<<"$out" && echo PASS || { echo "FAIL zshrc se corta: $out"; exit 1; }
