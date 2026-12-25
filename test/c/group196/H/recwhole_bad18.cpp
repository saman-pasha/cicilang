// an element of an array in the object that a reference names, its field read after the record was moved whole
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct s { own char *a; int n; };
struct st { s v[4]; int n; };
static void f(st &x) noexcept { const char *b = x.v[0].a; s t = move(x.v[0]); free(t.a); puts(b); }
int main() { static st z; z.v[0].a = strdup("x"); f(z); return 0; }
