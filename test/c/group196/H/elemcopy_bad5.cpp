#include <cstdio>
#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static void f(vec &l) noexcept { it t = l.items[1]; free(t.str); }
int main() { vec l = {(it *)calloc(2, sizeof(it)), 2, 2}; if (!l.items) return 1; l.items[0].str = strdup("a"); l.items[1].str = strdup("b"); f(l); for (int i = 0; i < l.n; i++) free(l.items[i].str); free(l.items); return 0; }
