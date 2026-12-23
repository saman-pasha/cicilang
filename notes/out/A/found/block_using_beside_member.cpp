#include <cstdio>
#include <utility>
struct Two { int a; int b; void swap(Two &o) { using std::swap; swap(b, o.b); swap(a, o.a); } };
int main() { Two a{1, 2}, b{3, 4}; a.swap(b); printf("%d %d\n", a.a, b.b); }
