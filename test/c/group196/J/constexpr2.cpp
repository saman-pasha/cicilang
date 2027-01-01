int f(int p) {
  constexpr int d3 = 1 / 0;
  static constexpr int d4 = 1 / 0;
  return 0;
}
constexpr int d5 = 1 / 0;
int zz(int);
int h(int p) {
  constexpr int a = zz(1.5);
  constexpr int b = p + 3, c = p;
  constexpr double e = p;
  return a + b + c;
}
