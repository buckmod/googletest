#include <gtest/gtest.h>

TEST(Strings, ComparesContent) { EXPECT_STREQ("buck", "buck"); }

#ifdef CUSTOM_MAIN
int main(int argc, char** argv) {
  testing::InitGoogleTest(&argc, argv);
  return RUN_ALL_TESTS();
}
#endif
