// its object moved into another whose scope ended
#include <cstdio>
#include <memory>
int main() { auto q = std::make_unique<int>(42); int *s = q.get(); { auto t = std::move(q); std::printf("%d\n", *t); } std::printf("%d\n", *s); return 0; }
