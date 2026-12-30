"""Register the upstream suite in the package's own workspace."""

_TESTS = {
    "gtest": [
        "googletest-listener-test",
        "googletest-param-test-test",
        "gtest-unittest-api_test",
        "gtest_assert_by_exception_test",
        "gtest_environment_test",
        "gtest_no_test_unittest",
        "gtest_premature_exit_test",
        "gtest_repeat_test",
        "gtest_skip_in_environment_setup_test",
        "gtest_stress_test",
        "gtest_test_macro_stack_footprint_test",
        "gtest_throw_on_failure_ex_test",
    ],
    "gtest_main": [
        "googletest-death-test-test",
        "googletest-filepath-test",
        "googletest-message-test",
        "googletest-options-test",
        "googletest-port-test",
        "googletest-printers-test",
        "googletest-test-part-test",
        "gtest-typed-test_test",
        "gtest_dirs_test",
        "gtest_main_unittest",
        "gtest_pred_impl_unittest",
        "gtest_prod_test",
        "gtest_skip_test",
        "gtest_sole_header_test",
        "gtest_unittest",
    ],
    "gmock": [
        "gmock-spec-builders_test",
        "gmock_stress_test",
    ],
    "gmock_main": [
        "gmock-actions_test",
        "gmock-cardinalities_test",
        "gmock-function-mocker_test",
        "gmock-internal-utils_test",
        "gmock-matchers-arithmetic_test",
        "gmock-matchers-comparisons_test",
        "gmock-matchers-containers_test",
        "gmock-matchers-misc_test",
        "gmock-more-actions_test",
        "gmock-nice-strict_test",
        "gmock-port_test",
        "gmock-pp-string_test",
        "gmock-pp_test",
        "gmock_ex_test",
        "gmock_link_test",
        "gmock_test",
    ],
}

_SECOND_SOURCE = {
    "googletest-param-test-test": "googletest-param-test2-test",
    "gtest-typed-test_test": "gtest-typed-test2_test",
    "gtest_prod_test": "production",
    "gmock_link_test": "gmock_link2_test",
}

def _test_dir(name):
    return "googlemock/test/" if name.startswith("gmock") else "googletest/test/"

def _deps(library):
    return [":" + library, ":gtest_root"] + ([":gmock_root"] if library.startswith("gmock") else [])

def _src(name):
    return ":source[{}]".format(name)

def _variants(files):
    # Compile the framework and each caller with matching language options.
    for suffix, flag in [("no_exception", "-fno-exceptions"), ("no_rtti", "-fno-rtti")]:
        for lib in ["gtest", "gmock"]:
            native.cxx_library(
                name = lib + "_" + suffix,
                srcs = [_src(lib)],
                compiler_flags = [flag],
                deps = [":" + lib + "_root"],
                exported_deps = [":" + lib + "_include"] + ([":gtest_" + suffix] if lib == "gmock" else []),
            )
    for name, srcs, lib, flag in [
        ("gtest_no_rtti_unittest", ["gtest_unittest", "gtest_main"], "gtest_no_rtti", "-fno-rtti"),
        ("gmock_no_rtti_test", ["gmock-spec-builders_test"], "gmock_no_rtti", "-fno-rtti"),
        ("gmock-more-actions_no_exception_test", ["gmock-more-actions_test", "gmock_main"], "gmock_no_exception", "-fno-exceptions"),
    ]:
        native.cxx_test(
            name = name,
            srcs = [_src(src) for src in srcs],
            deps = _deps(lib),
            compiler_flags = [flag],
        )
    files["death_ex"] = ["googletest/test/googletest-death-test_ex_test.cc"]
    for mode, value in [("catch", "1"), ("nocatch", "0")]:
        native.cxx_test(
            name = "gtest-death-test_ex_{}_test".format(mode),
            srcs = [_src("death_ex")],
            deps = _deps("gtest"),
            preprocessor_flags = ["-DGTEST_ENABLE_CATCH_EXCEPTIONS_=" + value],
        )

# The Python drivers inspect output and exit status, including deliberate failures.
_HELPERS = {
    "gtest": [
        "googletest-break-on-failure-unittest_",
        "googletest-color-test_",
        "googletest-env-var-test_",
        "googletest-failfast-unittest_",
        "googletest-filter-unittest_",
        "googletest-global-environment-unittest_",
        "googletest-list-tests-unittest_",
        "googletest-output-test_",
        "googletest-param-test-invalid-name1-test_",
        "googletest-param-test-invalid-name2-test_",
        "googletest-shuffle-test_",
        "googletest-uninitialized-test_",
        "gtest_list_output_unittest_",
        "gtest_xml_output_unittest_",
    ],
    "gtest_main": [
        "googletest-fail-if-no-test-linked-test-with-disabled-test_",
        "googletest-fail-if-no-test-linked-test-with-enabled-test_",
        "googletest-setuptestsuite-test_",
        "gtest_help_test_",
        "gtest_testbridge_test_",
        "gtest_xml_outfile1_test_",
        "gtest_xml_outfile2_test_",
    ],
    "gmock": ["gmock_output_test_"],
    "gmock_main": ["gmock_leak_test_"],
}

def _python_tests(files):
    for lib, helpers in _HELPERS.items():
        for name in helpers:
            files[name] = [_test_dir(name) + name + ".cc"]
            native.cxx_binary(name = name, srcs = [_src(name)], deps = _deps(lib))
    empty = "googletest-fail-if-no-test-linked-test-without-test_"
    native.cxx_binary(name = empty, srcs = [_src("gtest_main")], deps = [":gtest"])
    files["catch_ex"] = ["googletest/test/googletest-catch-exceptions-test_.cc"]
    throw = "googletest-throw-on-failure-test_"
    files[throw] = [_test_dir(throw) + throw + ".cc"]
    for helper, src, exceptions in [
        ("googletest-catch-exceptions-ex-test_", "catch_ex", True),
        ("googletest-catch-exceptions-no-ex-test_", "catch_ex", False),
        (throw, throw, False),
    ]:
        native.cxx_binary(
            name = helper,
            srcs = [_src(src)],
            deps = _deps("gtest" if exceptions else "gtest_no_exception"),
            compiler_flags = [] if exceptions else ["-fno-exceptions"],
        )

    outfiles = ["gtest_xml_outfile1_test_", "gtest_xml_outfile2_test_"]
    output = ["gtest_xml_output_unittest_", "gtest_no_test_unittest"]
    linked = [
        "googletest-fail-if-no-test-linked-test-with-disabled-test_",
        "googletest-fail-if-no-test-linked-test-with-enabled-test_",
    ]
    drivers = {
        "googletest-catch-exceptions-test": ["googletest-catch-exceptions-ex-test_", "googletest-catch-exceptions-no-ex-test_"],
        "googletest-fail-if-no-test-linked-test": linked + [empty],
        "googletest-fail-if-no-test-selected-test": linked,
        "googletest-json-outfiles-test": outfiles,
        "googletest-json-output-unittest": output,
        "googletest-throw-on-failure-test": [throw],
        "gtest_skip_check_output_test": ["gtest_skip_test"],
        "gtest_skip_environment_check_output_test": ["gtest_skip_in_environment_setup_test"],
        "gtest_xml_outfiles_test": outfiles,
        "gtest_xml_output_unittest": output,
    }
    for helpers in _HELPERS.values():
        for name in helpers:
            if name not in outfiles + output + linked:
                drivers[name[:-1]] = [name]
    for name, binaries in drivers.items():
        native.sh_test(
            name = name,
            test = "tests/driver.sh",
            args = ["$(location :source)", _test_dir(name) + name + ".py"] + [
                "$(location :{})".format(binary) for binary in binaries
            ],
        )

def _samples(files):
    implementations = {1: 1, 2: 2, 4: 4, 5: 1}
    for i in range(1, 11):
        name = "sample{}_unittest".format(i)
        files[name] = ["googletest/samples/{}.cc".format(name)]
        if i in implementations:
            files[name].append("googletest/samples/sample{}.cc".format(implementations[i]))
        native.cxx_test(
            name = name,
            srcs = [_src(name)],
            deps = [":gtest" if i in [9, 10] else ":gtest_main"],
        )

def upstream_tests():
    """Declare self-tests and return the source groups they need from the archive."""
    files = {}
    for lib, tests in _TESTS.items():
        for name in tests:
            sources = [name] + ([_SECOND_SOURCE[name]] if name in _SECOND_SOURCE else [])
            files[name] = [_test_dir(name) + src + ".cc" for src in sources]
            native.cxx_test(name = name, srcs = [_src(name)], deps = _deps(lib))
    _variants(files)
    _python_tests(files)
    _samples(files)
    return files
