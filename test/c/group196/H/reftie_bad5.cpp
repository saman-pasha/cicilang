#include <cstdio>
#include <cstdlib>
struct node { int k; }; struct two { own node *a; own node *b; };
static node &first(two &t) noexcept tie t.a { return t.a[0]; }
int main() { two t = {(node *)calloc(1, sizeof(node)), nullptr}; if (!t.a) return 1; node &f = first(t); f.k = 1; free(t.a); t.a = nullptr; printf("%d\n", f.k); return 0; }
