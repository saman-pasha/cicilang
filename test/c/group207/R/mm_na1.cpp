extern "C" int printf(const char *, ...);
struct T { int v; T(int v = 0) : v(v) { printf("T%d ", v); } T(const T &o) : v(o.v) { printf("c%d ", v); } T(T &&o) noexcept : v(o.v) { o.v = -1; printf("m%d ", v); } ~T() { printf("~%d ", v); } T &operator=(const T &o) { v = o.v; return *this; } }; struct P { int a; T b; long c = 4; };
P mkp(int k) { return {k, T(k + 1)}; } const T &cr(const T &t) { return t; } T g(5);
int main() { int i = 1, j = 2;
  { const T &r = mkp(1).b; printf("r%d\n", r.v); } { auto &&r = mkp(2).b; printf("r%d\n", r.v); } { auto r = mkp(3).b; printf("r%d\n", r.v); }
  { const T &r = (i, mkp(4).b); printf("r%d\n", r.v); } { const T &r = i ? mkp(5).b : mkp(6).b; printf("r%d\n", r.v); } { const T &r = i > j ? g : T(7); printf("r%d\n", r.v); } { auto &&r = (j, i > j ? T(8) : g); printf("r%d\n", r.v); }
  { const T &r = static_cast<T &&>(mkp(9).b); printf("r\n"); } { const auto &r = (i > j ? mkp(10).b : g); printf("r%d\n", r.v); } { auto &&r = (i, (j, T(11))); printf("r%d\n", r.v); } { const T &r = i < j ? static_cast<T &&>(g) : T(12); printf("r%d\n", r.v); } printf("g%d\n", g.v);
  { g = mkp(13).b; } { g = (i, mkp(14).b); } printf("|\n"); { const int &q = mkp(15).a; printf("%d\n", q); } { const int &q = (i, mkp(16).b.v); printf("%d\n", q); } return 0; }
