#include <cstdio>
struct Tag { int v; operator int() const { return v; } };
struct Plain { int x; Plain(int a) : x(a) {} };
struct K { void m(const Plain &p = Tag{6}) { std::printf("%d\n", p.x); } };
int main() { K k; k.m(); return 0; }
