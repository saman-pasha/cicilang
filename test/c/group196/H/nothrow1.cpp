// an owner beside the non-throwing new, in a function that throws nothing, and a record whose members have initializers of their own
#include <cstdio>
#include <cstdlib>
#include <new>
#include <stdexcept>
struct expr { int k; double v = 0; own expr *l = nullptr, *r = nullptr; };
static void drop(own expr *e) noexcept;
static own expr *node(int k, own expr *l, own expr *r) noexcept { own expr *e = new (std::nothrow) expr{k}; if (!e) { drop(move(l)); drop(move(r)); return nullptr; } e->l = move(l); e->r = move(r); return e; }
static int sum(const expr *e) noexcept { return e ? e->k + sum(e->l) + sum(e->r) : 0; }
static void drop(own expr *e) noexcept { if (!e) return; drop(move(e->l)); drop(move(e->r)); delete e; }
static int half(int n) { if (n % 2) throw std::runtime_error("odd"); return n / 2; }
static int quiet(int n) noexcept { own int *p = (int *)malloc(sizeof(int)); if (!p) return 0; *p = half(n); int r = *p; free(p); return r; }
struct two { int a; own char *s = nullptr; own char *t = nullptr; };
int main() {
  own expr *a = new (std::nothrow) expr{1}; if (a) a->l = new (std::nothrow) expr{2, 0.5}; own expr *b = new (std::nothrow) expr{4}; own int *c = new (std::nothrow) int[3]; delete[] c; if (b) { b->r = move(a); printf("%d\n", sum(b)); drop(move(b)); } else drop(move(a)); 
  own two *t = new two{7}; t->s = (char *)calloc(2, 1); if (t->s) t->s[0] = 'x'; printf("%d %s %d\n", t->a, t->s ? t->s : "-", quiet(8)); free(t->s); free(t->t); delete t; try { half(3); } catch (const std::exception &e) { puts(e.what()); }
  return 0;
}
