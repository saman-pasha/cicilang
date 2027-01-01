// a block of a local monotonic buffer handed out of its function
#include <cstdio>
#include <memory_resource>
static int *get() { std::pmr::monotonic_buffer_resource pool; std::pmr::polymorphic_allocator<int> al(&pool); int *p = al.allocate(4); p[0] = 3; return p; }
int main() { int *p = get(); std::printf("%d\n", p[0]); return 0; }
