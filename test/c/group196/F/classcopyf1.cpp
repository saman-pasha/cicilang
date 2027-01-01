// a class with an own pointer has no copy (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <cstring>
struct S { own char *p; int f() const { return p[0]; } ~S() { std::free(p); } };
static int take(S b) { return b.f(); }
int main() { S a = { strdup("x") }; std::printf("%d\n", take(S(a))); return 0; }
