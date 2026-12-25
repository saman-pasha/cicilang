// a member function's list holds the borrow: read after its block
#include <cstdio>
#include <cstdlib>
struct sub { const char *ud; own struct sub *next; };
static void sfree(own struct sub *s) noexcept { while (s) { own struct sub *n = move(s->next); free(s); s = move(n); } }
static own struct sub *mk(const char *u) noexcept { own struct sub *s = (struct sub *)calloc(1, sizeof *s); if (!s) return NULL; s->ud = u; return move(s); }
int main() { own struct sub *s = NULL; { char w[4] = "abc"; s = mk(w); } if (s) puts(s->ud); sfree(move(s)); return 0; }
