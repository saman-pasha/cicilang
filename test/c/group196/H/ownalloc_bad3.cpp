// an arena's block freed
#include <cstdio>
#include <cstdlib>
struct Arena {
    char buf[64]; std::size_t used = 0;
    int *allocate(std::size_t n) { int *r = reinterpret_cast<int *>(buf + used); used += n * sizeof(int); return r; }
    void deallocate(int *p, std::size_t) { std::free(p); }
};
int main() { Arena h; int *p = h.allocate(4); p[3] = 7; std::printf("%d\n", p[3]); h.deallocate(p, 4); return 0; }
