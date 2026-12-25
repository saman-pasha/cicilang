#include <cstdio>
#include <cstdlib>
#include <cstring>
struct node { own char *name; int k; };
struct sc { own node *v; int n; }; static node *at(sc &s, int i) noexcept tie s { return s.v + i; }
int main() { sc s = {(node *)calloc(1, sizeof(node)), 1}; if (!s.v) return 1; node *r = at(s, 0); r->k = 3; free(s.v); printf("%d\n", r->k); return 0; }
