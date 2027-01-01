#include <cstdio>
namespace n1 {
union UU { int i; float f; }; constexpr int uswap() { UU u{.i = 3}; u.f = 1.5f; return 1; } static_assert(uswap() == 1); int go() { return 0; }
}
namespace n2 {
union UU { int i; float f; }; constexpr int uswap() { UU u{.f = 3}; u.i = 1; return u.i; } static_assert(uswap() == 1); int go() { return 0; }
}
namespace n3 {
union UU { int i; char f; }; constexpr int uswap() { UU u{.i = 3}; u.f = 1; return u.f; } static_assert(uswap() == 1); int go() { return 0; }
}
namespace n4 {
union UU { int i; struct { int a, b; } s; }; constexpr int uswap() { UU u{.i = 3}; u.s.a = 1; u.s.b = 2; return u.s.a + u.s.b; } static_assert(uswap() == 3); int go() { return 0; }
}
namespace n5 {
union UU { int i; float f; int *p; }; constexpr int uswap() { int q = 7; UU u{.i = 3}; u.p = &q; *u.p = 9; u.f = 2.5f; u.f = u.f * 2; u.i = (int)u.f; return u.i + q; } static_assert(uswap() == 14); int go() { return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
}
