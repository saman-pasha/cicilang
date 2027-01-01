// a constexpr object of no constant initializer: a parameter, an object that is not const, a const one of no constant, a call
int gi; const int ci = 5; extern const int ei; const int di = gi; constexpr int kk = 7; int fn(int); constexpr int cf(int x) { return x + 1; } struct S { int a; constexpr S(int x) : a(x) {} }; struct P { int a; int b; }; constexpr int cz(int x) { return 10 / x; }
int f(int p, const int cp) {
  constexpr int c1 = p;
  constexpr int c2 = gi;
  constexpr int c3 = ci;
  constexpr int c4 = ei;
  constexpr int c5 = di;
  constexpr int c6 = fn(1);
  constexpr int c7 = cf(1);
  constexpr int c8 = cf(p);
  constexpr int c9 = cp;
  constexpr int d1 = kk + 1;
  constexpr int d2 = p + 1;
  constexpr int d3 = 1 / 0;
  constexpr S s2(3);
  constexpr P p2 = {1, 2};
  constexpr const int *q1 = &gi;
  constexpr int d5 = s2.a;
  constexpr int d6 = p2.b;
  const int l1 = p; constexpr int d7 = l1;
  const int l2 = 4; constexpr int d8 = l2;
  static constexpr int d9 = p;
  constexpr double e1 = p;
  constexpr double e2 = 1.5;
  constexpr int e3 = e2;
  constexpr int e4;
  int arr[2]; constexpr int e5 = sizeof arr;
  constexpr bool e6 = p > 1;
  return 0;
}
constexpr int g1 = gi;
constexpr int g2 = fn(2);
