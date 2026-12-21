#!/bin/bash
# ~/.config/zsh/local/ es de la máquina y de la capa privada: el repo público no gestiona nada ahí,
# pero el loader de zsh sí carga lo que haya.
cd "${1:-.}"; fail=0
n=$(chezmoi managed | grep -c '^\.config/zsh/local')
[ "$n" = 0 ] || { echo "FAIL $n rutas gestionadas en .config/zsh/local"; fail=1; }
chezmoi execute-template < dot_config/zsh/zshrc.tmpl | grep -q 'load_zsh_modules "local"' || { echo "FAIL el loader no carga local/"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
