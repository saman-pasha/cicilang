#include <cstdio>
#include <memory>
struct B { int *q; };
std::unique_ptr<B> make() { int x = 3; auto b = std::make_unique<B>(); b->q = &x; return b; }
int main() { auto b = make(); std::printf("%d\n", b->q != nullptr); return 0; }
