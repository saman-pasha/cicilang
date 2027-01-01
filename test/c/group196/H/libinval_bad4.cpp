// a unique_ptr reset
#include <cstdio>
#include <memory>
int main() { auto p = std::make_unique<int>(42); int *r = p.get(); p.reset(); std::printf("%d\n", *r); return 0; }
