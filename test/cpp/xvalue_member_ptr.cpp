#include <cstdio>
#include <utility>
struct S { int v; };
int main() { int *p; { S s{3}; int &&r = std::move(s.v); p = &r; } std::printf("%d\n", *p); return 0; }
