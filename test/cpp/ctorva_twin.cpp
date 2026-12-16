#include <cstdio>
struct W { int n; W() : n(1) {} W(...) : n(2) {} };
int main() { W b(3); std::printf("%d\n", b.n); return 0; }
