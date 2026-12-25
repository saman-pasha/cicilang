// the words of a constant call's arguments in clang++'s order (1.6.214)
constexpr int f8(signed char c) { return c; }
constexpr int two(signed char a, short b) { return a + b; }
constexpr int g1 = f8(200) + f8(201);
constexpr int g2 = two(200, 40000);
const int g4 = f8(200) + f8(201);
constexpr int g5 = f8(200) ? f8(201) : f8(202);
int main(int argc, char **) {
  constexpr int u = f8(200) + f8(201);
  const int w = f8(200) + f8(201);
  const int x = f8(300) + f8(301);
  constexpr int y = two(200, 40000) - f8(202);
  static_assert(f8(200) + f8(201) != 7, "");
  constexpr int z = f8(f8(200) + 300);
  return u + w + x + y + z;
}
