// uses of an uncaptured name: a constant's address and value, an inner lambda that captures by default, by an init-capture or not at all, on lines of their own (1.6.214)
int f(int p, int k) {
  const int ci = 4; int s = 3; constexpr int ce = 5;
  auto a = [] { const int *q = &ce; return ce + ci; };
  auto b = [] { const int &r = ci; return r; };
  auto c = [=] { return [] { return p; }; };
  auto d = [&] { return [] { return s + k; }; };
  auto e = [] { return [&] { return p; }; };
  auto g = [p] { return [] { return p; }; };
  auto h = [p] { return [=] { return p + k; }; };
  auto i = [] { return [s = 1] { return s; }(); };
  auto m = [] { return ci + ce; };
  auto a1 = [] {
    int z = 1;
    return [] {
      int y = 2;
      return p + y;
    };
  };
  auto b1 = [] {
    int z = 1;
    return [&] {
      int y = 2;
      return p + y;
    };
  };
  auto m1 = [k = 3,
    q = 4] {
    int z = q;
    return [] { return k + q; };
  };
  int u = 1, w = 2;
  auto l1 = [] { return w; };
  return 0;
}
