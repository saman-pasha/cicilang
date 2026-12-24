// two structs that hold pointers swapped through references: each holds what the other held (1.6.214)
#include <cstdio>
struct S { const char *n; int k; };
static void swap_(S &a, S &b) noexcept { S t = a; a = b; b = t; }
int main() { S *h = new S{}; S s = {"one", 1}; S t = {"two", 2}; swap_(s, t); *h = s; std::printf("%s\n", h->n); delete h; return 0; }
