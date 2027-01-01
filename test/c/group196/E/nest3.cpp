extern "C" int printf(const char *, ...);
constexpr int duff(int c) { int n = 0, k = (c + 3) / 4; switch (c % 4) { case 0: do { n++; case 3: n++; case 2: n++; case 1: n++; } while (--k > 0); } return n; }
static_assert(duff(7) == 7); static_assert(duff(8) == 8); static_assert(duff(1) == 1);
constexpr int ifs(int x) { int r = 0; switch (x) { if (0) { case 1: r = 10; } if (0) { case 2: r += 20; break; } for (;;) { case 3: r += 30; break; } { default: r += 40; } } return r; }
static_assert(ifs(1) == 80); static_assert(ifs(2) == 20); static_assert(ifs(3) == 70); static_assert(ifs(9) == 40);
constexpr int wh(int x) { int i = 0, r = 0; switch (x) { while (i < 3) { r += 100; case 5: r += 1; i++; continue; case 6: return 6; } } return r; }
static_assert(wh(5) == 203); static_assert(wh(6) == 6); static_assert(wh(1) == 0);
struct S { int f(int x) { switch (x) { case 0: { break; } if (x > 9) { case 4: printf("l "); } case 3: return 9; { default: return 7; } } return 0; } };
template <class T> T g(T x) { switch (x) { do { case 1: x++; case 2: x += 10; } while (x < 5); } return x; }
int main() {
  S s; printf("%d %d %d %d\n", s.f(0), s.f(4), s.f(3), s.f(8));
  printf("%d %d %d\n", g(1), g(2L) == 12, g(3));
  auto l = [](int k) { switch (k) { { case 6: return 60; } } return 0; }; printf("%d %d\n", l(6), l(5));
  for (int i = 1; i < 10; i++) printf("%d ", duff(i));
  for (int i = 0; i < 5; i++) printf("%d ", ifs(i));
  for (int i = 4; i < 8; i++) printf("%d ", wh(i));
  printf("\n");
}
