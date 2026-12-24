// what a capture list may name: a local of automatic storage, declared there
int gi; static int gs; int fn(int); struct S { int m; static int sm; int f() { auto a = [this] { return m; }; auto b = [m = m] { return m; }; return a() + b(); } };
int f(int a) {
  auto l1 = [&nosuch] { return 1; };
  auto l2 = [nosuch2] { return 1; };
  auto l3 = [gi] { return gi; };
  auto l4 = [&gs] { return gs; };
  auto l5 = [a, &l1] { return a; };
  return 0;
}
int g(int a) {
  int b = 1; const int c = 3; int arr[2] = {1, 2}; auto [x, y] = arr;
  auto l5 = [a, &b, c, arr] { return a + b + c + arr[0]; };
  auto l6 = [&](int p) { auto in = [p, a, &b] { return p + a + b; }; return in(); };
  auto l7 = [z = a, &w = b, l5]() mutable { auto in = [z, &w] { return z + w; }; return in() + l5(); };
  for (int i = 0; i < 2; i++) { auto l8 = [i, a] { return i; }; b += l8(); }
  if (int q = a) { auto l9 = [q] { return q; }; b += l9(); }
  try { throw 1; } catch (int e) { auto la = [e] { return e; }; b += la(); }
  auto lb = [](auto v) { auto in = [v] { return v; }; return in(); };
  return l5() + l6(1) + l7() + lb(2) + x + y;
}
template<class T> T h(T t) { T u = t; auto l = [t, u] { return t + u; }; return l(); }
template<class... Ts> int pk(Ts... ts) { auto l = [ts...] { return sizeof...(ts); }; return l(); }
int main() { S s; return g(1) + h(1) + pk(1, 2) + s.f() == 0; }
