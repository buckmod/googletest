#!/usr/bin/env bash
set -euo pipefail
root=$(realpath "$1")
script=$2
shift 2

# Upstream finds sibling executables in a single build directory. Give each
# driver a private directory so parallel tests can use the same report names.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for binary in "$@"; do
    ln -s "$(realpath "$binary")" "$work/$(basename "$binary")"
done
args=()
case "$script" in
    */googletest-output-test.py|*/googletest-json-output-unittest.py|*/gtest_xml_output_unittest.py)
        args+=(--no_stacktrace_support) ;;
esac
ulimit -c 0
cd "$work"
PYTHONPATH="$root" python3 -B "$root/$script" --build_dir="$work" "${args[@]}"
