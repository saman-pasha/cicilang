// the elements' own fields behind a C++ reference to what holds the array
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
struct two { struct vec a, b; };
struct cls { struct vec v; int n; void clear() noexcept { for (int i = 0; i < v.n; i++) { free(v.items[i].str); } v.n = 0; } };
static bool room(vec &l) noexcept { if (l.n < l.cap) return true; int c = l.cap ? 2 * l.cap : 2; own it *t = (it *)realloc(l.items, c * sizeof(it)); if (!t) return false; l.items = move(t); l.cap = c; return true; }
static void add(vec &l, int k, const char *s) noexcept { if (!room(l)) return; l.items[l.n].k = k; l.items[l.n].str = strdup(s); l.n++; }
static void put(vec &l, it v) noexcept { if (!room(l)) { free(v.str); return; } l.items[l.n++] = move(v); }
static void take(vec &l, it &v) noexcept { if (!room(l)) return; l.items[l.n++] = move(v); v = it{}; }
static void set(vec &l, int i, const char *s) noexcept { free(l.items[i].str); l.items[i].str = strdup(s); }
static void swp(vec &l, int i, int j) noexcept { it t = move(l.items[i]); l.items[i] = move(l.items[j]); l.items[j] = move(t); }
static it pop(vec &l) noexcept { return move(l.items[--l.n]); }
static own char *name(vec &l, int i) noexcept { own char *s = move(l.items[i].str); l.items[i].str = nullptr; return s; }
static void setb(two &t, int i, const char *s) noexcept { free(t.b.items[i].str); t.b.items[i].str = strdup(s); }
static void drop(vec &l) noexcept { for (int i = 0; i < l.n; i++) free(l.items[i].str); free(l.items); l.items = nullptr; l.n = l.cap = 0; }
static void show(const vec &l) noexcept { for (int i = 0; i < l.n; i++) printf("%d%s ", l.items[i].k, l.items[i].str ? l.items[i].str : "-"); puts(""); }
int main() {
  two t = {}; vec &l = t.a;
  add(t.a, 1, "a"); add(t.a, 2, "b"); put(t.a, it{3, strdup("c")}); it x = {4, strdup("d")}; take(t.a, x); show(t.a);
  if (x.str) puts("kept"); free(x.str);
  set(t.a, 1, "bb"); swp(t.a, 0, 3); show(t.a);
  it p = pop(t.a); puts(p.str); free(p.str); own char *q = name(t.a, 0); puts(q); free(q); show(l);
  add(t.b, 9, "z"); setb(t, 0, "zz"); show(t.b);
  cls c = {}; add(c.v, 5, "e"); add(c.v, 6, "f"); show(c.v); c.clear(); show(c.v); drop(c.v);
  drop(t.a); drop(t.b);
}
