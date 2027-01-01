// a list handed by a reference, its registration dead: read by a function that is given its nodes
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct sub { const char *ud; own struct sub *next; };
struct bus { own struct sub *subs; };
static void sfree(own struct sub *s) noexcept { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static void show(const struct sub *s) noexcept { for (; s; s = s->next) printf("%s ", s->ud); puts(""); }
static own struct sub *mk(const char *u) noexcept { own struct sub *s = (struct sub *)calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
static int on(struct bus &b, const char *ud) noexcept { own struct sub *s = mk(ud); if (!s) return -1; sfree(move(s->next)); s->next = move(b.subs); b.subs = move(s); return 0; }
int main() { struct bus b = {0}; { char w[4] = "abc"; on(b, w); show(b.subs); } show(b.subs); sfree(move(b.subs)); return 0; }
