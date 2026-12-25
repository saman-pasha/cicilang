// ... and to a local reference
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int k; };
static void puta(S &s) noexcept { char *&p = s.a; p = strdup("p"); }
int main() { S s = {}; puta(s); return s.k; }
