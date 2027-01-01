// ... a class of no template, its block given back on each road (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <cstddef>
struct Heap {
    int live = 0;
    int *allocate(std::size_t n) { live++; int *p = new int[n]; return p; }
    void deallocate(int *p, std::size_t n) { if (n == 0) { delete[] p; return; } live--; delete[] p; }
};
int main() { Heap h; int *p = h.allocate(4); p[3] = 7; std::printf("%d %d\n", p[3], h.live); h.deallocate(p, 4); std::printf("%d\n", h.live); return 0; }
