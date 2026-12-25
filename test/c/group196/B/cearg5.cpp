// ... in a static assertion, an enumerator, a nested call (1.6.214)
constexpr int f8(signed char c) { return c; }
constexpr int two(signed char a, short b) { return a + b; }
static_assert(f8(200) + f8(201) != 7, "");
static_assert(f8(202) == -54);
constexpr int g8 = f8(f8(200) + 300);
constexpr int g9 = f8(f8(200) + 201);
const int gA = f8(f8(300) + 301);
constexpr int gB = two(f8(200) + 201, f8(202) + 203);
constexpr int gC = -f8(200) * (f8(201) + f8(202));
constexpr int gD = (f8(200), f8(201));
enum { E1 = f8(200) + f8(201) };
int main() {
  static_assert(f8(203) == -53);
  static_assert(f8(204) + f8(205) != 7);
  constexpr int z = f8(f8(200) + 201);
  const int y = f8(f8(300) + 301);
  if constexpr (f8(200) + f8(201)) {}
  enum { E2 = f8(200) + f8(201) };
  int arr[f8(200) + f8(201) + 200];
  constexpr int zz = f8(200) + two(201, 40000) + f8(202);
  return z + y;
}
