// ... whose allocate asks operator new, called by the program too (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <vector>
template <class T> struct Plain {
    using value_type = T;
    Plain() = default;
    template <class U> Plain(const Plain<U> &) {}
    T *allocate(std::size_t n) { return static_cast<T *>(::operator new(n * sizeof(T))); }
    void deallocate(T *p, std::size_t) { ::operator delete(p); }
    bool operator==(const Plain &) const { return true; }
};
int main() { std::vector<int, Plain<int>> v; for (int i = 0; i < 20; i++) v.push_back(i); std::printf("%d\n", v[7]); Plain<int> a; int *q = a.allocate(3); q[0] = 1; std::printf("%d\n", q[0]); a.deallocate(q, 3); return 0; }
