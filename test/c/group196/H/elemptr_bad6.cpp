#include <cstdio>
#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
static void f(vec &l) noexcept { it &x = l.items[1]; it v = {1, strdup("v")}; free(x.str); x = move(v); free(v.str); }
int main() { vec l = {(it *)calloc(2, sizeof(it)), 2, 2}; if (!l.items) return 1; f(l); free(l.items[1].str); free(l.items); return 0; }
