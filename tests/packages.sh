#!/bin/bash
# Paquetes declarados en .chezmoidata/packages.yaml; las plantillas solo los recorren.
cd "${1:-.}"; fail=0; t=$(mktemp -d)
[ -f .chezmoidata/packages.yaml ] || { echo "FAIL falta .chezmoidata/packages.yaml"; exit 1; }
grep -qE '^(brew|cask) "' dot_config/homebrew/Brewfile.tmpl && { echo "FAIL Brewfile.tmpl con paquetes escritos a mano"; fail=1; }
grep -qE 'dnf install -y [a-zA-Z]' run_onchange_install-packages-fedora.sh.tmpl && { echo "FAIL script de Fedora con paquetes escritos a mano"; fail=1; }
for prof in personal work; do
  ip=$([ $prof = personal ] && echo true || echo false); iw=$([ $prof = work ] && echo true || echo false)
  for os in mac linux; do
    m=$([ $os = mac ] && echo true || echo false); l=$([ $os = linux ] && echo true || echo false)
    d="{\"profile\":\"$prof\",\"is_personal\":$ip,\"is_work\":$iw,\"is_macos\":$m,\"is_linux\":$l}"
    chezmoi execute-template --override-data "$d" < dot_config/homebrew/Brewfile.tmpl > "$t/B" || { echo "FAIL render Brewfile $prof/$os"; fail=1; }
    chezmoi execute-template --override-data "$d" < run_onchange_install-packages-fedora.sh.tmpl > "$t/F" || { echo "FAIL render Fedora $prof/$os"; fail=1; }
    bash -n "$t/F" || { echo "FAIL sintaxis Fedora $prof/$os"; fail=1; }
    if [ $os = mac ]; then
      grep -q '^brew "git"' "$t/B" || { echo "FAIL Brewfile mac sin base ($prof)"; fail=1; }
      brew bundle list --file="$t/B" --all > /dev/null 2>&1 || { echo "FAIL brew bundle no entiende el Brewfile ($prof)"; fail=1; }
      grep -q 'dnf install' "$t/F" && { echo "FAIL dnf en macOS ($prof)"; fail=1; }
    else
      grep -qE '^(brew|cask) ' "$t/B" && { echo "FAIL Brewfile con paquetes en Linux ($prof)"; fail=1; }
      grep -q 'fd-find' "$t/F" || { echo "FAIL Fedora sin base ($prof)"; fail=1; }
      # No están en los repos oficiales de Fedora: no pueden ser obligatorios (una sola transacción)
      req=$(sed -n '/^packages=(/,/^)/p' "$t/F")
      for n in ffmpeg; do grep -qx "    $n" <<<"$req" && { echo "FAIL $n obligatorio en Fedora ($prof)"; fail=1; }; done
    fi
    pers=$(cat "$t/B" "$t/F" | grep -c 'yt-dlp')
    if [ $prof = work ]; then [ "$pers" = 0 ] || { echo "FAIL yt-dlp en work/$os"; fail=1; }
    else [ "$pers" -ge 1 ] || { echo "FAIL falta yt-dlp en personal/$os"; fail=1; }; fi
  done
done
# Binarios de terminal sí (también los usa Claude Code); apps con ventana solo si el repo trae su configuración
bp=$(chezmoi execute-template --override-data '{"profile":"personal","is_macos":true,"is_linux":false}' < dot_config/homebrew/Brewfile.tmpl)
bw=$(chezmoi execute-template --override-data '{"profile":"work","is_macos":true,"is_linux":false}' < dot_config/homebrew/Brewfile.tmpl)
grep -q '^brew "kubernetes-cli"' <<<"$bw" || { echo "FAIL falta kubectl"; fail=1; }
grep -q '^brew "yq"' <<<"$bw" || { echo "FAIL falta yq"; fail=1; }
[ -n "$(grep '^cask' <<<"$bp$bw" | grep -v '^cask "font-')" ] && { echo "FAIL apps (cask) en el Brewfile público"; fail=1; }
grep -qE '^cask "(orbstack|tailscale-app|google-chrome|brave-browser|slack|claude-code|orca)"' <<<"$bp" && { echo "FAIL apps sin configuración en el Brewfile"; fail=1; }
[ -e run_once_install-claude-code.sh.tmpl ] && { echo "FAIL script de Claude Code"; fail=1; }
grep -qwE "tmux|duti" .chezmoidata/packages.yaml && { echo "FAIL tmux/duti sigue en los datos"; fail=1; }
# Retirados en la auditoría de paquetes
for x in coreutils findutils gnu-sed gawk grep wget font-fira-code-nerd-font mas spotify curl htop ncdu watch difftastic git-absorb tlrc imagemagick visual-studio-code firefox chatgpt orbstack tailscale-app google-chrome brave-browser discord rectangle resilio-sync maccy; do
  grep -qE "(brew|cask): $x[},]" .chezmoidata/packages.yaml && { echo "FAIL sigue $x"; fail=1; }; done
# Ni configuración ni documentación de lo retirado
git grep -qnE 'difft|DFT_|absorb|tldr|tmux|htop' -- dot_config README.md && { echo "FAIL quedan referencias a herramientas retiradas"; git grep -nE 'difft|DFT_|absorb|tldr|tmux|htop' -- dot_config README.md; fail=1; }
# gcloud solo en la capa de trabajo
grep -q gcloud .chezmoidata/packages.yaml && { echo "FAIL gcloud en los paquetes públicos"; fail=1; }
[ -e dot_config/zsh/ui/gcloud.zsh.tmpl ] && { echo "FAIL módulo gcloud en el repo público"; fail=1; }
[ $fail = 0 ] && echo PASS; exit $fail
