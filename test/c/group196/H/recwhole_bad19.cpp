// ... of a const one
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct s { own char *a; int n; };
struct st { s v[4]; int n; };
static void f(const st &x) noexcept { free(x.v[0].a); }
int main() { static st z; z.v[0].a = strdup("x"); f(z); return 0; }
