// C++'s constants that are none, in a function too: an undeclared name, a division by zero, each false assertion (1.6.196)
constexpr int z = 0, k = 5;
enum E { e1 = k % z, e2 = 3 };
enum F { f1 = k / z };
enum G { g1 = undecl1, g2 };
static_assert(undecl2 == 3, "x");
static_assert(k / z == 1);
int a[k / z];
int main() {
  enum H { h1 = k % z };
  static_assert(1 == 2, "one");
  static_assert(2 == 3, "two");
  static_assert(k == 4);
  switch (k) { case k / z: break; }
  return 0;
}
