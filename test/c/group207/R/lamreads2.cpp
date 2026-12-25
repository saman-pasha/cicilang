// ... and the uses of the object, each at its own place: an argument for a reference, an address, a reference's binding, a value thrown away.
struct V { void push(const int &x) { v = x; } void val(int x) { v = x; } int v = 0; template <class T> void both(const T &x) { v = x; } void ld(const long &x) { v = x; } };
int use(const int &r) { return r; } int usel(const long &r) { return (int)r; } int two(int a, const int &b) { return a + b; }
template <class T> const T &mx(const T &a, const T &b) { return a < b ? b : a; }
struct S { int m; };
int main() { const int kc = 7; int x = 2; static V sv; const double kd = 1.5;
  auto a = [] { return kc + use(kc); };
  auto b = [] { return two(kc, 1) + two(1, kc); };
  auto c = [] { V v; v.val(kc); v.ld(kc); v.push(kc); return v.v; };
  auto d = [] { const int &r = kc; return r; };
  auto e = [] { const long &r = kc; return (int)r + usel(kc); };
  auto f = [] { return mx(kc, 3); };
  auto g = [] { const int *p = &kc; return *p; };
  auto h = [] { return static_cast<const int &>(kc) + static_cast<const long &>(kc); };
  auto i = [] { return (kc, 1); };
  auto j = [] { auto &r = kc; const auto &s = kd; return r; };
  auto k = [] { return [&r = kc] { return r; }() + [r = kc] { return r; }() + [kc] { return kc; }(); };
  auto l = []() -> const int & { return kc; };
  auto m = [] { sv.val(kc); sv.push(kc); sv.both(kc); };
  S s = {3};
  auto n = [] { return (int)sizeof(x) + x; };
  auto o = [] { return noexcept(s.m) + s.m; };
  return 0; }
