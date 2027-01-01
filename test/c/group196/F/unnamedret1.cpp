auto f(int x) { struct { int p, q; } r{x, 2}; return r; }
auto g(int x) { union { int i; float z; } u; u.i = x; return u; }
template <class T> auto h(T t) { struct { T v; int n; } s{t, sizeof(T)}; return s; }
int main() {
  auto [a, b] = f(1); auto l = [] { struct { int p, q; } r{1, 2}; return r; }; auto s = l();
  int x = 3, y = 4; auto [c, d] = [&] { struct { int p, q; } r{x, y}; return r; }();
  auto k = [](int t) { if (t) { struct { int w; } o{t}; return o.w; } return 0; };
  return a + b - 3 + s.p + s.q - 3 + c + d - 7 + g(5).i - 5 + h('a').n - 1 + h(2.5).n - 8 + (h(1L).v - 1) + k(2) - 2;
}
