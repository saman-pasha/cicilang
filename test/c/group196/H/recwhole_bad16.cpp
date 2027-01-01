// a local that a reference holds by its address, its field freed twice
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct s { own char *a; int n; };
struct reg { s *cur; };
static void bind(reg &r, s &x) noexcept { r.cur = &x; }
int main() { s t = {strdup("x"), 1}; reg r; bind(r, t); free(t.a); free(r.cur->a); return 0; }
