// the blocks of memory resources: a parameter's handed out, a local buffer's, new_delete's given back, the default one's
#include <cstdio>
#include <memory_resource>
static int *get(std::pmr::memory_resource *r) { std::pmr::polymorphic_allocator<int> al(r); int *p = al.allocate(4); p[0] = 3; return p; }
static void give(std::pmr::memory_resource *r, own int *p) { r->deallocate(p, 4 * sizeof(int), alignof(int)); }
static int pool() { std::pmr::monotonic_buffer_resource b; std::pmr::polymorphic_allocator<int> al(&b); int *p = al.allocate(2); p[1] = 5; int *q = static_cast<int *>(b.allocate(sizeof(int), alignof(int))); *q = 6; return p[1] + *q; }
static int back() { std::pmr::polymorphic_allocator<int> al(std::pmr::new_delete_resource()); int *p = al.allocate(1); *p = 7; int k = *p; al.deallocate(p, 1); return k; }
static int dflt() { std::pmr::polymorphic_allocator<int> al; int *p = al.allocate(1); *p = 8; int k = *p; al.deallocate(p, 1); return k; }
int main() { std::pmr::memory_resource *r = std::pmr::new_delete_resource(); int *p = get(r); std::printf("%d\n", p[0]); r->deallocate(p, 4 * sizeof(int), alignof(int)); std::pmr::memory_resource &d = *std::pmr::get_default_resource(); int *q = get(&d); give(&d, q); std::printf("%d %d %d\n", pool(), back(), dflt()); return 0; }
