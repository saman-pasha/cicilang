// the library's own objects, which nothing frees
#include <cstdio>
#include <memory_resource>
int main() {
    std::pmr::memory_resource *r = std::pmr::new_delete_resource(), *d = std::pmr::get_default_resource(), *n = std::pmr::null_memory_resource();
    std::printf("%d %d\n", r == d, r == n); return 0;
}
