// a deallocate that gives the block back on one road only
#include <cstdio>
#include <cstdlib>
struct Heap {
    int *allocate(std::size_t n) { return static_cast<int *>(std::malloc(n * sizeof(int))); }
    void deallocate(int *p, std::size_t n) { if (n) std::free(p); }
};
int main() { Heap h; int *p = h.allocate(4); p[3] = 7; std::printf("%d\n", p[3]); h.deallocate(p, 4); return 0; }
