#include <cstdio>
struct T { int k; ~T() noexcept(false) { if (k) throw 1; } };
int main() { T *t = new T{0}; own int *p = new int(3); delete t; std::printf("%d\n", *p); delete p; return 0; }
