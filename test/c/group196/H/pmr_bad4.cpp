// a plain parameter given back to a resource: two calls would free one block twice
#include <cstdio>
#include <memory_resource>
static void give(std::pmr::memory_resource *r, int *p) { r->deallocate(p, 4 * sizeof(int), alignof(int)); }
int main() { std::pmr::memory_resource *d = std::pmr::get_default_resource(); int *q = static_cast<int *>(d->allocate(16, 4)); std::printf("%d\n", q != nullptr); give(d, q); give(d, q); return 0; }
