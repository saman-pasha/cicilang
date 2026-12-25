#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; }; struct vec { own struct it *items; int n, cap; };
struct pl { struct vec v; int n; };
static void drop(vec &l) noexcept { free(l.items); l.items = nullptr; }
int main(int c, char **a) { pl p = {{(it *)calloc(1, 8)}}, q = {{(it *)calloc(1, 8)}}; vec &r = c > 1 ? p.v : q.v; drop(r); free(p.v.items); return 0; }
