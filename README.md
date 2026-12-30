# GoogleTest for Buckmod

Use [GoogleTest and GoogleMock 1.18.0](https://github.com/google/googletest/releases/tag/v1.18.0)
with Buck2 on Linux. The package downloads one verified upstream archive.
Your workspace supplies the C++ toolchain, standard library and link style.

## Add a test

Add GoogleTest from the official Registry in a
[Buck2 C++ Starter](https://github.com/buckmod/buck2-cpp-starter) workspace.
Use `--dev` to keep the framework local to the project running the tests.

```sh
./buckmod add buckmod/googletest@1.18.0.1 --dev --yes
./buck2 mod check
```

To try a local checkout in `vendor/googletest`, use
`./buckmod add buckmod/googletest --dev --path vendor/googletest --yes` instead.

Choose one target for each test executable. GoogleMock exports GoogleTest
and each default entry point exports its framework.

| Target | Public headers | Entry point |
| --- | --- | --- |
| `googletest//:gtest` | `<gtest/gtest.h>` | Your own `main` |
| `googletest//:gtest_main` | `<gtest/gtest.h>` | GoogleTest |
| `googletest//:gmock` | Both frameworks | Your own `main` |
| `googletest//:gmock_main` | Both frameworks | GoogleMock |

For example, add this target to `tests/BUCK` and run
`./buck2 test //tests:clock`. The test source can include
`<gmock/gmock.h>` and use both `TEST` and `MOCK_METHOD`.

```python
cxx_test(
    name = "clock",
    srcs = ["mock.cc"],
    deps = ["googletest//:gmock_main"],
)
```

For a test that imports a named module, compile the test with
`cxx_module_binary` and register the executable with `sh_test`. Keep
framework headers in the test translation unit. Here the Starter's
`math` module provides the function under test.

```python
cxx_module_binary(
    name = "math_test",
    srcs = ["math_test.cc"],
    deps = ["//math:math", "googletest//:gtest_main"],
)

sh_test(name = "module", test = ":math_test")
```

See the [test source](tests/math_test.cc) and [consumer targets](tests/consumer.BUCK).
The package uses upstream's standalone defaults. GoogleTest uses POSIX
threads and its own matching and diagnostic facilities. The application
controls RTTI and exception support through its toolchain.

## Verify the package

The root workspace registers the upstream tests and examples. It needs
DotSlash, Python 3, GNU ar and either Clang with libc++ or GCC with
libstdc++. The consumer checks also use Git, Copier 9.19.3 and the
Starter's C++ module tools.

```sh
python3 tests/check_suite.py
tests/upstream.sh clang
tests/upstream.sh gcc
tests/consumer.sh clang
tests/consumer.sh gcc
```

Set `JOBS` to change the number of concurrent build actions. To run just
one test use `./buck2 test //:gmock_link_test -c cxx.compiler=gcc`.
The Python drivers verify subprocess exit codes, signal handling and
report contents. Each driver runs in its own temporary directory.

For a new upstream release, update the URL, SHA-256 and archive prefix
in [BUCK](BUCK), then set the four-part package version in
[MODULE.bzl](MODULE.bzl). The fourth field is the packaging revision,
starting at 1 for each upstream release. Run `./buck2 mod resolve` and
check the [test inventory](tests/upstream.bzl) against the new sources.
