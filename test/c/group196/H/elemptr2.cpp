// the same through C++ references to elements
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
struct wrap { vec v; int m; };
static void swap2(vec &l) noexcept { it &x = l.items[1]; it &y = l.items[2]; it t = move(x); x = move(y); y = move(t); }
static void swap(it &a, it &b) noexcept { it t = move(a); a = move(b); b = move(t); }
static void sort(vec &l) noexcept { for (int i = 0; i + 1 < l.n; i++) for (int j = 0; j + 1 < l.n - i; j++) if (strlen(l.items[j].str) < strlen(l.items[j + 1].str)) swap(l.items[j], l.items[j + 1]); }
static void set(it &x, const char *s) noexcept { free(x.str); x.str = strdup(s); }
static void renew(vec &l) noexcept { for (int i = 0; i < l.n; i++) { it &x = l.items[i]; free(x.str); x = it{x.k + 1, strdup("r")}; } }
static void inside(vec &l) noexcept { wrap w = {move(l), 1}; w.v.n = 2; free(w.v.items[2].str); l = move(w.v); }
static void show(const vec &l) noexcept { for (int i = 0; i < l.n; i++) printf("%d%s ", l.items[i].k, l.items[i].str); puts(""); }
int main() {
  vec l = {(it *)calloc(3, sizeof(it)), 3, 3}; if (!l.items) return 1;
  for (int i = 0; i < 3; i++) { l.items[i].k = i; l.items[i].str = strndup("abc", i + 1); }
  show(l); swap2(l); show(l); sort(l); show(l); set(l.items[0], "zero"); inside(l); show(l); renew(l); show(l);
  for (int i = 0; i < l.n; i++) free(l.items[i].str); free(l.items); return 0;
}
