"""Find upstream tests that are missing from the Buck2 test graph."""

import json
import subprocess
from pathlib import Path


def buck(*args):
    return subprocess.check_output(
        ["./buck2", *args], cwd=Path(__file__).resolve().parents[1], text=True
    ).strip()


source = Path(buck("build", "//:source", "--show-full-simple-output"))
graph = json.loads(
    buck(
        "uquery",
        'deps(kind("^(cxx_test|sh_test)$", //:))',
        "--json",
        "--output-attribute",
        "^(srcs|args|sub_targets)$",
    )
)
groups = graph["root//:source"]["sub_targets"]
used = set()
for label, target in graph.items():
    if not label.startswith("root//:"):
        continue
    used.update(target.get("args", []))
    for src in target.get("srcs", []):
        if src.startswith("root//:source["):
            used.update(groups[src.removeprefix("root//:source[").removesuffix("]")])

# The two aggregate files include tests that we compile individually.
expected = {
    path.relative_to(source).as_posix()
    for pattern in ("*/test/*.cc", "*/test/*.py", "googletest/samples/*.cc")
    for path in source.glob(pattern)
    if path.name not in ("gtest_all_test.cc", "gmock_all_test.cc")
    and not path.name.endswith("_utils.py")
}
if missing := sorted(expected - used):
    raise SystemExit("Missing test inputs\n" + "\n".join(missing))
