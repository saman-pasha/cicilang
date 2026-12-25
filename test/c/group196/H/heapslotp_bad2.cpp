// ... after its delete
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int n; }; struct P { own int *p; };
int main() { own P *v = new P[2]{}; defer(v) { for (int i = 0; i < 2; i++) delete v[i].p; delete[] v; } v[0].p = new int(4); int *b = v[0].p; delete v[0].p; v[0].p = nullptr; printf("%d\n", *b); return 0; }
