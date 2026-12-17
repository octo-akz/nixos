#!/usr/bin/env bash
# Keeps hand-tuned app settings from silently changing across updates.
#   config-guard.sh preview   build new system, closure diff, name guarded apps whose version changed
#   config-guard.sh switch    snapshot, nixos-rebuild switch, report drift
#   config-guard.sh snap      record a manifest of guarded files
#   config-guard.sh check     compare current files with the last manifest
#   config-guard.sh paths     print guarded paths (for home-allowlist.txt)
set -euo pipefail
FLAKE="$HOME/nixos#nixos"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/config-guard"
MAN="$STATE/manifest.tsv"

# app -> "package-name-regex|paths relative to $HOME (globs ok)". Single source of truth.
declare -A APPS=(
  [kitty]="kitty|.config/kitty"
  [yazi]="yazi|.config/yazi"
  [mpv]="mpv|.config/mpv"
  [btop]="btop|.config/btop"
  [nvim]="neovim|.config/nvim"
  [firefox]="firefox|.mozilla/firefox/profiles.ini .mozilla/firefox/*/user.js .mozilla/firefox/*/chrome"
  [newsboat]="newsboat|.config/newsboat"
  [rmpc]="rmpc|.config/rmpc"
  [zathura]="zathura|.config/zathura"
  [fish]="fish|.config/fish"
  [git]="git|.config/git"
)

manifest() {   # app<TAB>kind<TAB>value<TAB>path ; kind: file(sha256) | hm(store symlink) | link(other)
  cd "$HOME"
  local app p f t
  for app in "${!APPS[@]}"; do
    # shellcheck disable=SC2086
    for p in ${APPS[$app]#*|}; do
      [ -e "$p" ] || [ -L "$p" ] || continue
      while IFS= read -r f; do
        if [ -L "$f" ]; then
          t=$(readlink "$f")
          case $t in
            /nix/store/*) printf '%s\thm\t-\t%s\n' "$app" "$f" ;;
            *)            printf '%s\tlink\t%s\t%s\n' "$app" "$t" "$f" ;;
          esac
        else
          printf '%s\tfile\t%s\t%s\n' "$app" "$(sha256sum "$f" | cut -d' ' -f1)" "$f"
        fi
      done < <(find "$p" \( -type f -o -type l \) -not -name fish_variables \
                 -not -path '*/watch_later/*' -not -name '*.log' 2>/dev/null | sort)
    done
  done | sort -t$'\t' -k4
}

snap() {
  mkdir -p "$STATE"
  [ -f "$MAN" ] && cp "$MAN" "$MAN.prev"
  manifest > "$MAN.new" && mv "$MAN.new" "$MAN"
  echo "config-guard: snapshot of $(wc -l < "$MAN") files"
}

check() {
  [ -f "$MAN" ] || { echo "config-guard: no snapshot yet (run: config-guard.sh snap)"; return 0; }
  local now; now=$(mktemp); manifest > "$now"
  awk -F'\t' '
    NR==FNR { old[$4]=$2 "\t" $3; app[$4]=$1; next }
    { seen[$4]=1; new[$4]=$2 "\t" $3; app[$4]=$1 }
    END {
      for (p in old) {
        if (!(p in seen)) printf "%s\tMISSING\t%s\n", app[p], p
        else if (old[p]!=new[p]) {
          split(old[p],o,"\t"); split(new[p],n,"\t")
          printf "%s\tCHANGED\t%s%s\n", app[p], p, (o[1]!=n[1] ? " (" o[1] "->" n[1] ")" : "")
        }
      }
      for (p in new) if (!(p in old)) printf "%s\tNEW\t%s\n", app[p], p
    }' "$MAN" "$now" | sort > "$now.d"
  local rc=0
  if [ -s "$now.d" ]; then
    echo "config-guard: differs from last snapshot (hm = Home Manager symlink):"
    awk -F'\t' '{ printf "  %-9s %-8s %s\n", $1, $2, $3 }' "$now.d"; rc=1
  else
    echo "config-guard: guarded config unchanged."
  fi
  rm -f "$now" "$now.d"; return $rc
}

preview() {
  local tmp out app regex hits=0
  tmp=$(mktemp -d); trap 'rm -rf "$tmp"' RETURN
  (cd "$tmp" && nixos-rebuild build --flake "$FLAKE")
  out=$(readlink -f "$tmp/result")
  nix store diff-closures /run/current-system "$out" | tee "$tmp/diff"
  echo; echo "== guarded apps whose version changed:"
  for app in "${!APPS[@]}"; do
    regex=${APPS[$app]%%|*}
    if grep -qE "^$regex(-[a-zA-Z0-9_.]+)*: " "$tmp/diff"; then echo "  $app"; hits=1; fi
  done
  [ $hits = 1 ] || echo "  none"
  echo "(built, not activated: nrt to try, nrs to switch)"
}

case "${1:-}" in
  preview) preview ;;
  switch)  snap; sudo nixos-rebuild switch --flake "$FLAKE"; check || true ;;
  snap)    snap ;;
  check)   check ;;
  paths)   for a in "${!APPS[@]}"; do tr ' ' '\n' <<<"${APPS[$a]#*|}"; done | sort -u ;;
  *) sed -n '2,7p' "$0"; exit 2 ;;
esac
