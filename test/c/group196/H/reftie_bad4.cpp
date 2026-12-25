#include <cstdio>
#include <cstdlib>
#include <cstring>
struct node { own char *name; int k; }; struct sc { own node *v; int n; };
static node &at(sc &s, int i) noexcept tie s { return s.v[i]; }
int main() { sc s = {(node *)calloc(1, sizeof(node)), 1}; if (!s.v) return 1; s.v[0].name = strdup("a"); const char *b = at(s, 0).name; free(s.v[0].name); s.v[0].name = nullptr; free(s.v); if (b) puts(b); return 0; }
