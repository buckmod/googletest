load("//tests:upstream.bzl", "upstream_tests")

test_files = upstream_tests() if get_cell_name() == get_root_cell_name() else {}

http_archive(
    name = "source",
    urls = ["https://codeload.github.com/google/googletest/tar.gz/v1.18.0"],
    sha256 = "6e3191c1455468b3fc35a417fb565c1c5071aee1b7e7f85e30cf48a98d37d8b5",
    strip_prefix = "googletest-1.18.0",
    sub_targets = {
        "gtest": ["googletest/src/gtest-all.cc"],
        "gtest_main": ["googletest/src/gtest_main.cc"],
        "gtest_include": ["googletest/include"],
        "gtest_root": ["googletest"],
        "gmock": ["googlemock/src/gmock-all.cc"],
        "gmock_main": ["googlemock/src/gmock_main.cc"],
        "gmock_include": ["googlemock/include"],
        "gmock_root": ["googlemock"],
    } | test_files,
)

# Each amalgamated source includes .cc files relative to its own source root.
[
    prebuilt_cxx_library(
        name = name,
        header_only = True,
        header_dirs = [":source[{}]".format(name)],
    )
    for name in ["gtest_include", "gtest_root", "gmock_include", "gmock_root"]
]

cxx_library(
    name = "gtest",
    srcs = [":source[gtest]"],
    deps = [":gtest_root"],
    exported_deps = [":gtest_include"],
    exported_linker_flags = ["-pthread"],
    visibility = ["PUBLIC"],
)

cxx_library(
    name = "gtest_main",
    srcs = [":source[gtest_main]"],
    exported_deps = [":gtest"],
    visibility = ["PUBLIC"],
)

cxx_library(
    name = "gmock",
    srcs = [":source[gmock]"],
    deps = [":gmock_root"],
    exported_deps = [":gmock_include", ":gtest"],
    visibility = ["PUBLIC"],
)

cxx_library(
    name = "gmock_main",
    srcs = [":source[gmock_main]"],
    exported_deps = [":gmock"],
    visibility = ["PUBLIC"],
)
