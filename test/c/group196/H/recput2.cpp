// the same through C++ references
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct it { int k; own char *str; }; struct vec { own struct it *items; int n; };
static void push(struct vec *l, struct it *v) noexcept { l->items[l->n++] = move(*v); *v = it{}; }
static void push2(struct vec &l, struct it &v) noexcept { l.items[l.n++] = move(v); v = it{}; }
static void push3(struct vec *l, struct it &v) noexcept { l->items[l->n++] = move(v); v.str = nullptr; }
int main() {
  vec l = {(it *)calloc(4, sizeof(it)), 0}; if (!l.items) return 1;
  it x = {1, strdup("a")}; push(&l, &x); x = it{2, strdup("b")}; push2(l, x); x.k = 3; x.str = strdup("c"); push3(&l, x);
  for (int i = 0; i < l.n; i++) { printf("%d%s ", l.items[i].k, l.items[i].str); free(l.items[i].str); } puts(x.str ? "kept" : "");
  free(l.items); return 0;
}
