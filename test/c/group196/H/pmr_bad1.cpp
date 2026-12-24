// a polymorphic_allocator's block is a borrow of the allocator: one never given back is a leak that is taken
#include <cstdio>
#include <memory_resource>
int main() {
    std::pmr::polymorphic_allocator<int> al(std::pmr::new_delete_resource());
    int *p = al.allocate(4);
    p[0] = 3; std::printf("%d\n", p[0]);
    return 0;
}
