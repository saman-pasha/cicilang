extern "C" int printf(const char *, ...);
struct S { int n; S() : n(1) {} S(const char *s) : n(s[0]) {} int k() { return n; } int k() const { return -n; } S &operator+=(const S &o) { n += o.n; return *this; } };
struct T { int n; int k() { return ++n; } int c() const { return n; } }; int ov(int &) { return 1; } int ov(double &) { return 2; } int ov(const int &) { return 3; }
struct H { S m[2]; int sum() const { int r = 0; for (auto &x : m) r += x.k(); return r; } int sum2() { int r = 0; for (auto &x : m) r += x.k(); return r; } };
int main() {
  S a[3] = { "a", "b", "c" }; const S b[2]; T t[] = { 1, 2 }; int i[2] = { 1, 2 }; double d[2] = { 1.5, 2.5 }; const int ci[1] = { 4 }; T *pt[2] = { &t[0], &t[1] };
  for (auto &s : a) { s += "\1"; printf("%d ", s.k()); } for (auto &s : b) printf("%d ", s.k()); for (const auto &s : a) printf("%d ", s.k()); for (auto &&s : a) printf("%d ", s.k()); printf("\n");
  for (auto &x : t) printf("%d ", x.k()); for (auto x : t) printf("%d ", x.k()); for (const auto &x : t) printf("%d ", x.c()); for (auto x : pt) printf("%d ", x->k()); for (auto *x : pt) printf("%d ", x->n); printf("\n");
  for (auto &x : i) printf("%d ", ov(x)); for (auto &x : d) { x *= 2; printf("%d ", ov(x)); } for (auto &x : ci) printf("%d ", ov(x)); for (auto x : d) printf("%g ", x); H h; printf("%d %d\n", h.sum(), h.sum2());
  static T st[2] = { 5, 6 }; for (auto &x : st) x.k(); auto l = [&] { int r = 0; for (auto &x : a) r += x.k(); for (auto &x : st) r += x.n; return r; }; printf("%d\n", l());
}
template <class U> int all(U (&u)[2]) { int r = 0; for (auto &x : u) r += x.k(); return r; } int useall(T (&t)[2]) { return all(t); }
