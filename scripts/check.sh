#!/usr/bin/env bash
# 用多組參數檢查模型（只求值不算圖，幾秒內完成）。
# Evaluate the model with several parameter sets without rendering.
set -euo pipefail
cd "$(dirname "$0")/.."

OPENSCAD="${OPENSCAD:-openscad}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail=0

# 新版 OpenSCAD 把 echo 和錯誤寫進 .echo 檔，舊版印在終端機；兩邊都看。
# Newer builds write echo/assert messages into the .echo file, older ones to the console.
run() {
  rm -f "$tmp/out.echo"
  local rc=0
  "$OPENSCAD" -o "$tmp/out.echo" "$@" spool.scad >"$tmp/log" 2>&1 || rc=$?
  cat "$tmp/out.echo" >>"$tmp/log" 2>/dev/null || true
  [ "$rc" -eq 0 ] && ! grep -qE 'ERROR|WARNING|[Aa]ssertion' "$tmp/log"
}

expect_ok() {
  if run "$@"; then echo "ok    $*"; else echo "FAIL  $* (expected to pass)"; cat "$tmp/log"; fail=1; fi
}
expect_fail() {
  if run "$@"; then echo "FAIL  $* (expected an assertion)"; cat "$tmp/log"; fail=1; else echo "ok    $* (rejected as expected)"; fi
}

expect_ok
sed 's/^/      /' "$tmp/log"   # 印出預設參數的資訊 / show info for the defaults
expect_ok -D height=12 -D inner_diameter=14 -D outer_diameter=30 -D bore_diameter=0 \
          -D thread_pitch=2 -D hub_wall=1.6 -D plug_wall=1.6
expect_ok -D height=80 -D inner_diameter=60 -D outer_diameter=200 -D wire_diameter=1.75 \
          -D bore_diameter=40 -D flange_thickness=3
expect_ok -D rim_holes=0 -D edge_chamfer=0 -D hub_hole=false -D flange_hole=false
for part in base cap assembled cutaway; do
  expect_ok -D "part=\"$part\""
done

expect_fail -D inner_diameter=20 -D bore_diameter=15
expect_fail -D inner_diameter=30 -D outer_diameter=31
expect_fail -D height=6

exit $fail
