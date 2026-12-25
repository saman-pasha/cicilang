// the program's own allocator class under a vector (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <new>
#include <vector>
static int live = 0;
template <class T> struct Counting {
    using value_type = T;
    Counting() = default;
    template <class U> Counting(const Counting<U> &) {}
    T *allocate(std::size_t n) { live++; if (void *p = std::malloc(n * sizeof(T))) return static_cast<T *>(p); throw std::bad_alloc(); }
    void deallocate(T *p, std::size_t) { live--; std::free(p); }
    bool operator==(const Counting &) const { return true; }
};
int main() { { std::vector<int, Counting<int>> v; for (int i = 0; i < 20; i++) v.push_back(i); std::printf("%d %d\n", v[7], live); } std::printf("%d\n", live); return 0; }
