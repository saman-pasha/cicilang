// THE WORDS OF AN INITIALIZER THAT THE COMPILER FOLDS (1.6.218)
constexpr int id(int x) { return x; }
constexpr bool c0 = id(0) || id(3);
constexpr int c1 = (id(2), 3);
constexpr int c2 = id(1) << 2 + 1;
constexpr int c3 = id(1) & id(2) == 2;
constexpr signed char c4 = (signed char)id(300);
constexpr bool c5 = !id(2) == 1;
constexpr int c6 = id(1) == 1 ? 2 : 3 + 1;
constexpr double c7 = id(3) / 2;
constexpr unsigned c8 = id(-1);
bool g0 = id(0) || id(3);
int g1 = (id(2), 3);
int g2 = id(1) << 2 + 1;
int g3 = id(1) & id(2) == 2;
signed char g4 = id(300);
bool g5 = !id(2) == 1;
unsigned g7 = id(-1);
float g8 = id(16777217);
int g9 = 3.5 + id(1);
int gg = id(3) == id(3);
bool gb = id(1) + 1;
int main() {
  constexpr bool l0 = id(0) || id(3);
  constexpr int l1 = (id(2), 3);
  constexpr int l2 = id(1) << 2 + 1;
  static int s1 = (id(2), 3);
  static signed char s4 = id(300);
  static bool s5 = !id(2) == 1;
  return l0 + l1 + l2 + s1 + s4 + s5;
}
constexpr long lid(long x) { return x; }
float ga = lid(16777217); signed char gc = lid(300); unsigned char gu = lid(-2);
constexpr float fs(double c) { return c; }
float gf = fs(1e300); bool gl = +[](int q) { return q; };
