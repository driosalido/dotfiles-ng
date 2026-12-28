#!/bin/bash
# Solo el perfil personal usa SSH para los repos propios; los ajenos siguen por HTTPS.
cd "${1:-.}"; fail=0; d=$(mktemp -d); : > "$d/empty.toml"
for p in personal work mixed; do
  chezmoi --config "$d/empty.toml" execute-template --init --promptChoice "Machine profile=$p" --promptString "Work git email=w@example.com" < .chezmoi.toml.tmpl > "$d/$p.toml"
  chezmoi --config "$d/$p.toml" --source "$PWD" execute-template < dot_config/git/config.tmpl > "$d/$p.git"
  url() { git init -q "$d/r" 2>/dev/null; GIT_CONFIG_GLOBAL="$d/$p.git" GIT_CONFIG_NOSYSTEM=1 git -C "$d/r" ls-remote --get-url "$1"; }
  own=$(url https://github.com/driosalido/x.git); other=$(url https://github.com/Homebrew/brew.git)
  want=https://github.com/driosalido/x.git; [ $p = personal ] && want=git@github.com:driosalido/x.git
  [ "$own" = "$want" ] || { echo "FAIL $p: repo propio -> $own"; fail=1; }
  [ "$other" = https://github.com/Homebrew/brew.git ] || { echo "FAIL $p: repo ajeno -> $other"; fail=1; }
done
rm -rf "$d"; [ $fail = 0 ] && echo PASS; exit $fail
