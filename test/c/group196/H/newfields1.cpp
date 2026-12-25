// the own fields of an object that a new-expression makes with no constructor
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; own char *c; int k; int len() const noexcept { return a ? (int)std::strlen(a) : 0; } };
struct R { own char *a; int k; own char *b; };
int main() {
  own S *h = new S{}; h->a = strdup("braces"); std::printf("%s %d %d\n", h->a, h->len(), h->k); std::free(h->a); delete h;
  own S *g = new S(); g->c = strdup("parens"); std::printf("%s %d\n", g->c, g->k); std::free(g->c); delete g;
  own S *f = new S; f->a = strdup("none"); f->c = nullptr; std::printf("%s\n", f->a); std::free(f->a); delete f;
  own R *r = new R{nullptr, 2}; r->a = strdup("list"); r->b = strdup("rest"); std::printf("%s %d %s\n", r->a, r->k, r->b); std::free(r->a); std::free(r->b); delete r; return 0;
}
