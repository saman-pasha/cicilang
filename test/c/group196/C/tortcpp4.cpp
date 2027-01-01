#include <stddef.h>
#ifndef _CICILANG_STDDEF_H
#define own
#endif
extern "C" int printf(const char *, ...);
extern "C" void *malloc(unsigned long); extern "C" void free(void *);
class Str {
  own char *p; int n; static int live;
  static int len(const char *s) { int k = 0; while (s[k]) ++k; return k; }
public:
  class Iter { const char *q; public: explicit Iter(const char *x) : q(x) {} char operator*() const { return *q; } Iter &operator++() { ++q; return *this; } bool operator!=(const Iter &o) const { return q != o.q; } };
  Str(const char *s = "") : p(new char[len(s) + 1]), n(len(s)) { for (int i = 0; i <= n; i++) p[i] = s[i]; ++live; }
  Str(const Str &o) : Str(o.p) {}
  Str(Str &&o) noexcept : p(o.p), n(o.n) { o.p = nullptr; o.n = 0; ++live; }
  Str &operator=(Str o) noexcept { own char *t = p; p = o.p; o.p = t; int m = n; n = o.n; o.n = m; return *this; }
  ~Str() { delete[] p; --live; }
  char &operator[](int i) { return p[i]; }
  char operator[](int i) const { return p[i]; }
  int size() const { return n; }
  const char *c() const { return p ? p : "(null)"; }
  friend Str operator+(const Str &a, const Str &b) { Str r; delete[] r.p; r.n = a.n + b.n; r.p = new char[r.n + 1]; for (int i = 0; i < a.n; i++) r.p[i] = a.p[i]; for (int i = 0; i <= b.n; i++) r.p[a.n + i] = b.p[i]; return r; }
  Str &operator+=(const Str &o) { return *this = *this + o; }
  friend bool operator==(const Str &a, const Str &b) { if (a.n != b.n) return false; for (int i = 0; i < a.n; i++) if (a.p[i] != b.p[i]) return false; return true; }
  Iter begin() const { return Iter(p); } Iter end() const { return Iter(p + n); }
  static int count() { return live; }
  explicit operator bool() const { return n > 0; }
};
int Str::live = 0;
enum class Color : unsigned char { Red = 1, Green, Blue = 7 };
constexpr Color operator|(Color a, Color b) { return Color(unsigned(a) | unsigned(b)); }
struct Outer { enum Kind { K1, K2 = 5 }; struct Inner { Kind k; int v() const { return k * 2; } } in{ K2 }; static constexpr int N = 3; int a[N] = { 1, 2 }; };
Str make(int i) { if (i % 2) return "odd"; Str s("even"); return s; }
int main() {
  {
    Str a("abc"), b = a, c; c = a + b; c += "!"; b[1] = 'X'; const Str d = c; Str e(static_cast<Str &&>(a));
    printf("%s %s %s %d %c %s %d\n", a.c(), b.c(), c.c(), c.size(), d[3], e.c(), Str::count());
    int sum = 0; for (int i = 0; i < d.size(); i++) sum += d[i]; printf("%d %d %d\n", sum, d == c, bool(Str()));
    Str arr[3] = { "x", "odd", "even" }; Str mm = make(1), nn = make(2); printf("%s %s\n", mm.c(), nn.c()); for (auto &s : arr) { s += "y"; } printf("%s %s %s %d\n", arr[0].c(), arr[1].c(), arr[2].c(), Str::count());
    Str h[2]{ "p", "q" }; printf("%s%s %d\n", h[0].c(), h[1].c(), Str::count());
  }
  Outer o; printf("%d %d %d %d %d %d\n", Str::count(), int(Color::Green | Color::Blue), o.in.v(), o.a[1], o.a[2], Outer::K2);
}
