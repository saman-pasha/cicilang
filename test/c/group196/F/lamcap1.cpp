int x = 9;
void t(int x, int y, int z) {
  auto a = [] { int k = x + x;
    k += y;
    return k + x; };
  auto b = [] { return sizeof(x); };
  auto c = [y, &z] { return x; };
  auto d = [q = 1] { return x + q; };
  auto e = [&] { return [] { return x; }; };
  auto f = []() { x = 1; y = 2; };
}
void u(int p) {
  extern int x;
  static int s;
  const int ci = 4;
  constexpr double cd = 2.5;
  const int &r = p;
  int arr[3];
  auto a = [] { return x + s + ci + (int)cd; };
  auto c = [] { return r; };
  auto d = [] { return arr[1]; };
  auto e = [] { const int *q = &ci; return *q; };
  auto f = [](int p) { return p; };
  auto g = [] { return [p = 1] { return p; }(); };
  auto i = [] { struct L { int p; } l{1}; return l.p; };
  auto j = [] { decltype(p) z = 1; return z; };
  auto k = [](auto v) { return v + p; };
  auto l = [] { return [&] { return p; }; };
}
struct S { int v; void m(int k) {
  auto a = [this] { return v + k; };
  auto b = [] { return k; }; } };
int g(int u) {
  int w = 0;
  return [](int k) {
    int m = k;
    return m + w;
  }(u);
}
