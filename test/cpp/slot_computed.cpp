#include <cstdio>
struct H { int *p; };
void computed(H &h) { int x = 3; int **slot = &h.p; *slot = &x; }
int main() { H h{nullptr}; computed(h); std::printf("%d\n", h.p != nullptr); return 0; }
