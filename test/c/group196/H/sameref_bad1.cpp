// an owner whose member function gives new memory to a null field
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; own char *c; int k; void fill() noexcept { std::free(a); a = strdup("f"); } };
static void fill(S &s) noexcept { std::free(s.a); s.a = strdup("r"); }
int main() { own S *h = new S{}; h->fill(); delete h; return 0; }
