#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compiler=${1:-clang}
./buck2 mod check
targets=$(./buck2 uquery 'kind("^(cxx_test|sh_test)$", //:)')
[[ -n $targets ]]
mapfile -t suite <<< "$targets"
./buck2 test "${suite[@]}" -c "cxx.compiler=$compiler" -j "${JOBS:-8}" --keep-going
