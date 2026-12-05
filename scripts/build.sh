#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
: "${CIQ_SDK:?Set CIQ_SDK to your installed Connect IQ SDK directory}"
: "${CIQ_KEY:?Set CIQ_KEY to your private DER developer key path}"
compiler="$CIQ_SDK/bin/monkeyc"
[[ -x "$compiler" ]] || { echo "Compiler not found: $compiler" >&2; exit 1; }
[[ -f "$CIQ_KEY" ]] || { echo "Developer key not found" >&2; exit 1; }
mkdir -p "$root/build"
"$compiler" -f "$root/apps/ruuvi-ble/monkey.jungle" -d venu2plus -o "$root/build/RuuviBLE.prg" -y "$CIQ_KEY" -l 1 -w -r
"$compiler" -f "$root/apps/ruuvi-temp/monkey.jungle" -d venu2plus -o "$root/build/RuuviTemp.prg" -y "$CIQ_KEY" -l 1 -w -r
echo "Built both PRGs in $root/build"
