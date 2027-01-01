#include <new>
#include <cstdio>
struct S { int k; S(int j) : k(j) {} };
int main() { alignas(S) char b[sizeof(S)]; S *s = new (b) S(4); int a; int *p = new (&a) int(3); std::printf("%d %d\n", s->k, *p); }
