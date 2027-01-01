// a borrow of an element's field after a function took the element by a reference
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int n; }; struct P { own int *p; };
static void rel(S &s) noexcept { free(s.a); s.a = nullptr; } int main() { own S *v = (own S *)calloc(2, sizeof(S)); if (!v) return 1; v[1].a = strdup("x"); const char *b = v[1].a; rel(v[1]); puts(b); free(v); return 0; }
