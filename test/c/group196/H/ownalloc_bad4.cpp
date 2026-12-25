// a block given back twice
#include <cstdio>
#include <cstdlib>
struct Heap {
    int *allocate(std::size_t n) { return static_cast<int *>(std::malloc(n * sizeof(int))); }
    void deallocate(int *p, std::size_t) { std::free(p); }
};
int main() { Heap h; int *p = h.allocate(4); p[3] = 7; std::printf("%d\n", p[3]); h.deallocate(p, 4); h.deallocate(p, 4); return 0; }
