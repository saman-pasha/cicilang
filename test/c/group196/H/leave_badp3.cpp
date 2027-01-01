// a lambda that captures the struct
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int k; };
static void puta(S &s) noexcept { auto f = [&] { std::free(s.a); s.a = strdup("p"); }; f(); }
int main() { S s = {}; puta(s); return s.k; }
