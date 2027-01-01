// a field given to a reference parameter may hold new memory
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int k; };
static void put(char *&p) noexcept { p = strdup("p"); }
static void puta(S &s) noexcept { put(s.a); }
int main() { S s = {}; puta(s); return s.k; }
