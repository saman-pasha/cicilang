int g(void);
int main(void) {
  int v = 3;
  auto const a = v; const auto b = v; auto p = &v; static auto c = 4;
  auto __attribute__((unused)) d = g(); auto volatile e = v; auto x1 = 1, x2 = 2; for (auto i = 0; i < 3; i++) v += i;
  return a + b + *p + c + d + e + x1 + x2 + v;
}
auto const gg = 7; static auto g2 = 3; constexpr auto g3 = 2;
int g(void) { return gg + g2 + g3; }
