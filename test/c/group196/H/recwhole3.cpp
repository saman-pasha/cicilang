// a record that owns, moved whole in C++: through a pointer, through references, into and out of static storage
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct s { own char *a; int n; };
struct st { s v[4]; int n; };
struct node { int k; own node *next; };
static s g; static s tab[2];
static s mk(const char *t) noexcept { s r = {strdup(t), 1}; return move(r); }
static void swp(s *v, int i, int j) noexcept { s t = move(v[i]); v[i] = move(v[j]); v[j] = move(t); }
static void swt(s *v, int i, int j) noexcept { s t = move(v[i]); s u = move(t); v[i] = move(v[j]); v[j] = move(u); }
static void swr(s &x, s &y) noexcept { s t = move(x); x = move(y); y = move(t); }
static void swm(st &x, int i, int j) noexcept { s t = move(x.v[i]); x.v[i] = move(x.v[j]); x.v[j] = move(t); }
static void put(st &x, const char *t) noexcept { free(x.v[x.n].a); x.v[x.n++].a = strdup(t); }
static void cut(node *l) noexcept { node *slow = l, *fast = l->next; while (fast && fast->next) { slow = slow->next; fast = fast->next->next; } own node *r = move(slow->next); slow->next = nullptr; while (r) { own node *q = move(r->next); free(r); r = move(q); } }
int main() {
  g = mk("a"); g = mk("b"); tab[0] = move(g); tab[1] = move(tab[0]); puts(tab[1].a); tab[1] = s{nullptr, 0};
  s x = mk("x"), y = mk("y"); swp(&x, 0, 0); swt(&y, 0, 0); swr(x, y); puts(x.a); free(x.a); free(y.a);
  static st z; put(z, "one"); put(z, "two"); swm(z, 0, 1); puts(z.v[0].a); free(z.v[0].a); free(z.v[1].a);
  own node *l = nullptr; for (int i = 0; i < 4; i++) { own node *n = (own node *)calloc(1, sizeof *n); if (!n) break; n->k = i; n->next = move(l); l = move(n); }
  if (l) cut(l); for (node *p = l; p; p = p->next) printf("%d ", p->k); puts(""); while (l) { own node *n = move(l->next); free(l); l = move(n); }
  return 0;
}
