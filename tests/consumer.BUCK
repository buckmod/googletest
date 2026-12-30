[
    cxx_test(
        name = lib + "-" + style,
        srcs = ["mock.cc" if lib.startswith("gmock") else "test.cc"],
        preprocessor_flags = [] if lib.endswith("_main") else ["-DCUSTOM_MAIN"],
        deps = ["googletest//:" + lib],
        link_style = style,
    )
    for lib in ["gtest", "gtest_main", "gmock", "gmock_main"]
    for style in ["static", "shared"]
]

cxx_module_binary(
    name = "math_test",
    srcs = ["math_test.cc"],
    deps = [
        "//math:math",
        "googletest//:gtest_main",
    ],
)

sh_test(
    name = "module",
    test = ":math_test",
)
