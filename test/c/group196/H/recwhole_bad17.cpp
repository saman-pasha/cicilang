// a reference's object moved whole and never given a value again
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct s { own char *a; int n; };
static void f(s &x) noexcept { s t = move(x); free(t.a); }
int main() { s t = {strdup("x"), 1}; f(t); free(t.a); return 0; }
