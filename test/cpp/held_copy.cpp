#include <cstdio>
#include <vector>
struct Holder { std::vector<int *> v; };
Holder keep() { int x = 3; Holder h; h.v.push_back(&x); Holder c = h; return c; }
int main() { Holder h = keep(); std::printf("%zu\n", h.v.size()); return 0; }
