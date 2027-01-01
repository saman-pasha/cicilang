// an allocator class of the program's over the library's allocator (1.6.214)
#include <cstdio>
#include <memory>
struct Wrap {
    std::allocator<int> in; int n = 0;
    int *allocate(std::size_t k) { n++; return in.allocate(k); }
    void deallocate(int *p, std::size_t k) { n--; in.deallocate(p, k); }
};
int main() { Wrap w; int *p = w.allocate(4); p[2] = 5; std::printf("%d %d\n", p[2], w.n); w.deallocate(p, 4); std::printf("%d\n", w.n); return 0; }
