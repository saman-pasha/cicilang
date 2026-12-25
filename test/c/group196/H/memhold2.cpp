// what new memory holds, in C++: through a reference, a member function and a destructor
#include <cstdio>
#include <cstdlib>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) noexcept { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) noexcept { for (; s; s = s->next) printf("%s ", s->ud); puts(""); }
static own struct sub *mk(const char *u) noexcept { own struct sub *s = (struct sub *)calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
static int on(struct bus &b, const char *ud) noexcept { own struct sub *s = mk(ud); if (!s) return -1; s->next = move(b.subs); b.subs = move(s); return 0; }
struct List { own struct sub *h; List() noexcept : h(nullptr) {} ~List() { sfree(move(h)); } void add(const char *u) noexcept { own struct sub *s = mk(u); if (!s) return; s->next = move(h); h = move(s); } void print() const noexcept { show(h); } };
int main() {
  struct bus b = {0}; { char w[4] = "abc"; on(b, w); on(b, "lit"); show(b.subs); } sfree(move(b.subs));
  List l; { char w[4] = "def"; l.add(w); l.add("ghi"); l.print(); }
  own struct sub *s = NULL; { char w[4] = "jkl"; s = mk(w); show(s); } struct sub *q = s; if (q) { q->ud = "mno"; puts(q->ud); show(s); } sfree(move(s));
  return 0;
}
