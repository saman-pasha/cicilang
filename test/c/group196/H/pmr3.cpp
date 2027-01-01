// ... over the library's own resource (1.6.214)
#include <cstdio>
#include <memory_resource>
struct Mine : std::pmr::memory_resource {
    int n = 0;
    void *do_allocate(std::size_t k, std::size_t a) override { n++; return std::pmr::new_delete_resource()->allocate(k, a); }
    void do_deallocate(void *p, std::size_t k, std::size_t a) override { n--; std::pmr::new_delete_resource()->deallocate(p, k, a); }
    bool do_is_equal(const std::pmr::memory_resource &o) const noexcept override { return this == &o; }
};
int main() { Mine m; int *a = static_cast<int *>(m.allocate(16, 4)); a[0] = 1; int *b = a; std::printf("%d %d\n", m.n, b[0]); m.deallocate(a, 16, 4); std::printf("%d\n", m.n); std::pmr::memory_resource *d = std::pmr::get_default_resource(); int *q = static_cast<int *>(d->allocate(16, 4)); *q = 4; std::printf("%d\n", *q); d->deallocate(q, 16, 4); return 0; }
