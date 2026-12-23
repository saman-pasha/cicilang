int g; const int cg = 2; double d;
auto *p = &g, *q = &g, r = g;
auto a = &g, b = &g; const auto c = 1, *e = &g;
int main() { int k = 1; double x = 2; const int *w = &cg;
  auto a = k, *p = &k; auto *q = &k, b = 3, **z = &q; auto &r = k, m = 4; const auto n = 5, *o = &k; auto *u = w, v = cg + 1 ? cg : 1;
  auto &&f = 1, h = 2; static auto s = 1, *t = &k; for (auto i = 0, *j = &k; i < 1; i++) k += *j;
  return a + *p + *q + b + **z + r + m + n + *o + *u + f + h + s + *t + *::p + ::r + (::a == ::b) + ::c + *::e; }
