// a memory_resource's block used after its deallocate, and one never given back: taken
#include <cstdio>
#include <memory_resource>
static void use(std::pmr::memory_resource &r) {
    int *p = static_cast<int *>(r.allocate(16)), *q = static_cast<int *>(r.allocate(16));
    p[0] = 3; q[0] = 4; std::printf("%d\n", p[0]);
    r.deallocate(p, 16);
    std::printf("%d %d\n", p[0] != 77, q[0]);
}
int main() { use(*std::pmr::new_delete_resource()); return 0; }
