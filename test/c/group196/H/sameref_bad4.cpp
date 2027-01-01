// a reference to one struct
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; own char *c; int k; void fill() noexcept { std::free(a); a = strdup("f"); } };
static void fill(S &s) noexcept { std::free(s.a); s.a = strdup("r"); }
int main() { S s = {}; S &q = s; q.a = strdup("x"); return s.k; }
