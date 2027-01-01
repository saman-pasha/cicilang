// ... read after the object's delete
#include <cstdio>
struct S { int v; int *val() { return &v; } };
int main() { S *p = new S{3}; int *q = p->val(); delete p; std::printf("%d\n", *q); return 0; }
