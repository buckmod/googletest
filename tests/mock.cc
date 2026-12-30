#include <gmock/gmock.h>

struct Clock {
  MOCK_METHOD(int, Now, (), (const));
};

TEST(ClockTest, ReturnsMockTime) {
  Clock clock;
  EXPECT_CALL(clock, Now()).WillOnce(testing::Return(42));
  EXPECT_EQ(clock.Now(), 42);
}

#ifdef CUSTOM_MAIN
int main(int argc, char** argv) {
  testing::InitGoogleMock(&argc, argv);
  return RUN_ALL_TESTS();
}
#endif
