#!/usr/bin/env bash
# Pre-install / pre-switch checks. Run from anywhere; run `git add -A` first
# (flakes only see tracked files). Activates nothing.
set -euo pipefail
cd "$(dirname "$0")/.."
step() { printf '\n== %s\n' "$*"; }
T='.#nixosConfigurations.nixos.config.system.build.toplevel'

step "1/4  package names exist (expect: [ ])"
nix eval --impure --file scripts/check-pkgs.nix

step "2/4  evaluate the whole system"
nix eval "$T.drvPath" --show-trace

step "3/4  build"
out=$(nix build "$T" --no-link --print-out-paths)
echo "$out"

step "4/4  closure size"
nix path-info -Sh "$out"
echo "largest single paths:"
nix path-info -rs "$out" | sort -k2 -n | tail -15 | numfmt --field=2 --to=iec
