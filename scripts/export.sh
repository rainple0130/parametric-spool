#!/usr/bin/env bash
# 匯出兩個零件的 STL / Export both parts as STL.
#
#   ./scripts/export.sh [-D name=value ...]
#
# 例 / example:
#   ./scripts/export.sh -D height=50 -D inner_diameter=40 -D outer_diameter=100 -D wire_diameter=0.8
#
# 環境變數 / env: OPENSCAD（執行檔，預設 openscad）、OUT（輸出資料夾，預設 out）
set -euo pipefail
cd "$(dirname "$0")/.."

OPENSCAD="${OPENSCAD:-openscad}"
OUT="${OUT:-out}"
mkdir -p "$OUT"

# 新版 OpenSCAD 有 Manifold 引擎，螺紋快上百倍 / use the fast backend when available
extra=()
if "$OPENSCAD" --help 2>&1 | grep -q -- '--backend'; then
  extra+=(--backend=manifold)
fi
# 二進位 STL 檔案小很多 / binary STL is much smaller
if "$OPENSCAD" --help 2>&1 | grep -q -- '--export-format'; then
  extra+=(--export-format=binstl)
fi

for part in base cap; do
  echo "==> $OUT/spool_$part.stl"
  "$OPENSCAD" ${extra[@]+"${extra[@]}"} -o "$OUT/spool_$part.stl" -D "part=\"$part\"" "$@" spool.scad
done
