// a constexpr function's call as the constant operand of a logical operator (1.6.218)
constexpr int id(int x) { return x; }
constexpr long lid(long x) { return x; }
struct K { static constexpr int v() { return 4; } constexpr operator int() const { return 5; } };
int f(int a, K k) {
  bool e5 = id(0) || id(3);
  bool e6 = a && lid(7);
  bool e7 = a || K::v();
  bool e8 = a || k.v();
  bool e9 = a && id(1);
  bool ea = (a > 1) && id(4);
  bool eb = a && id(a);
  if (a || id(8)) return 1;
  if (a || K()) return 1;
  bool ec = a || (id(3) == 3);
  bool ed = a && sizeof(a);
  bool ee = a || __builtin_popcount(7);
  return e5 + e6 + e7 + e8 + e9 + ea + eb + ec + ed + ee;
}
int g = id(2) || id(3);
