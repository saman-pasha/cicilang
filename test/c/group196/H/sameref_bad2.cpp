// new memory through a reference to one of two structs
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; own char *c; int k; void fill() noexcept { std::free(a); a = strdup("f"); } };
static void fill(S &s) noexcept { std::free(s.a); s.a = strdup("r"); }
int main(int c, char **) { S s = {}, t = {}; S &q = c > 1 ? s : t; q.a = strdup("x"); std::free(s.a); return 0; }
