// a struct that owns given back by value out of what a reference to const names
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *a; int k; };
static S copy(const S &s) noexcept { return s; }
int main() { S s = {}; s.a = strdup("w"); S t = copy(s); std::free(s.a); std::free(t.a); return s.k; }
