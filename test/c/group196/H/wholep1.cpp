// a plain struct that owns, moved whole through references and pointers, and initializers
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int k; };
static void init(S &s) noexcept { s.a = nullptr; s.k = 1; }
static void swap_(S &a, S &b) noexcept { S t = a; a = b; b = t; }
static S mk(const char *t) noexcept { S s = {}; s.a = strdup(t); return s; }
static void set(S &d, S v) noexcept { std::free(d.a); d = v; }
static void show(const S &s) noexcept { std::printf("%s %d\n", s.a ? s.a : "-", s.k); }
int main() {
  own S *h = new S{}; S s; init(s); show(s); s.a = strdup("one"); S t = {}; swap_(s, t); show(s); show(t); set(s, mk("two")); show(s);
  *h = s; show(*h); S u = *h; delete h; show(u); std::free(u.a); std::free(t.a); return 0;
}
