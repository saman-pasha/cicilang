// a result that is a reference, tied to what it names a part of
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct node { own char *name; int parent; float x, y; };
struct scene {
  own node *v = nullptr; int n = 0, cap = 0;
  ~scene() { for (int i = 0; i < n; i++) free(v[i].name); free(v); }
  int add(const char *name, int parent, float x, float y) noexcept {
    if (n == cap) { int c = cap ? cap * 2 : 4; own node *t = (node *)realloc(v, c * sizeof(node)); if (!t) return -1; v = move(t); cap = c; }
    node &k = v[n]; k.name = strdup(name); k.parent = parent; k.x = x; k.y = y; return n++;
  }
  node *begin() noexcept tie this { return v; }
  node *end() noexcept tie this { return v + n; }
  const node &operator[](int i) const noexcept tie this { return v[i]; }
  bool rename(int i, const char *to) noexcept { if (i < 0 || i >= n) return false; node &k = v[i]; free(k.name); k.name = strdup(to); return true; }
  template <class F> void walk(F f) const { for (int i = 0; i < n; i++) { float x = 0, y = 0; for (int j = i; j >= 0; j = v[j].parent) { x += v[j].x; y += v[j].y; } f(v[i].name, x, y); } }
};
struct two { own node *a; own node *b; };
static node &at(scene &s, int i) noexcept tie s { return s.v[i]; }
static node *ptr(scene &s, int i) noexcept tie s { return s.v + i; }
static node &first(two &t) noexcept tie t.a { return t.a[0]; }
static float width(scene &s) noexcept { float lo = 0, hi = 0; for (node &k : s) { if (k.x < lo) lo = k.x; if (k.x > hi) hi = k.x; } return hi - lo; }
int main() {
  scene s; int root = s.add("root", -1, 1, 1), a = s.add("arm", root, 2, 0); s.add("hand", a, 0, 3); s.add("leg", root, -1, -2); s.add("foot", 3, 0, -2);
  s.rename(a, "left arm"); s.rename(99, "x"); s.walk([](const char *n, float x, float y) { printf("%s(%g,%g) ", n, x, y); });
  const char *b = s[2].name; if (b) printf("| %s", b); printf(" %g", width(s)); for (node &k : s) k.x *= 2; printf(" %g %s\n", width(s), s[0].name);
  node &r = at(s, 1); r.x = 5; at(s, 2).y = 6; const char *c = at(s, 3).name; node *p = ptr(s, 4); if (c) printf("%s %g %g\n", c, r.x, p->y);
  two t = {(node *)calloc(1, sizeof(node)), (node *)calloc(1, sizeof(node))}; if (t.a && t.b) { node &f = first(t); free(t.b); t.b = nullptr; f.x = 2; printf("%g\n", f.x); } free(t.a); free(t.b);
  node &(*pf)(scene &, int) noexcept = at; pf(s, 0).y = 4; printf("%g\n", s[0].y); return 0;
}
