#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compiler=${1:-clang}
work=$(mktemp -d)
cleanup() {
    if [[ -d $work/app/buck-out ]]; then
        (cd "$work/app" && ./buck2 kill) || true
    fi
    rm -rf "$work"
}
trap cleanup EXIT

copier copy --trust --defaults --vcs-ref v0.7.2 gh:buckmod/buck2-cpp-starter "$work/app"
mkdir -p "$work/app"/{vendor/googletest,tests}
cp -R .buckconfig .buckconfig.d BUCK MODULE.bzl tests "$work/app/vendor/googletest/"
cp tests/consumer.BUCK "$work/app/tests/BUCK"
cp tests/*.cc "$work/app/tests/"

cd "$work/app"
./buckmod add buckmod/googletest --dev --path vendor/googletest --yes
./buck2 mod check
./buck2 uquery 'deps(//tests:gtest_main-static)' > "$work/graph"
if grep -q '//:gmock' "$work/graph"; then
    echo "gtest_main pulled in GoogleMock" >&2
    exit 1
fi
./buck2 uquery 'kind("^(cxx_test|sh_test)$", googletest//:)' > "$work/targets"
if [[ -s $work/targets ]]; then
    echo "Upstream self-tests are visible in a consuming workspace" >&2
    exit 1
fi
./buck2 test //tests: -c "cxx.compiler=$compiler" -m no_symbols -j "${JOBS:-8}" --keep-going
