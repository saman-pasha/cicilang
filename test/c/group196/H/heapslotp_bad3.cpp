// ... read through a reference, the element freed by its index
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int n; }; struct P { own int *p; };
int main() { own S *v = (own S *)calloc(2, sizeof(S)); if (!v) return 1; v[1].a = strdup("x"); S &r = v[1]; const char *b = r.a; free(v[1].a); puts(b); free(v); return 0; }
