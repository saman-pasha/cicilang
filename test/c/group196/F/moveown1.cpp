#include <cstdio>
#include <cstdlib>
struct O { own int *p; int get() const noexcept { return *p; } };
O make(int k) noexcept { O o; o.p = (int *)malloc(sizeof(int)); *o.p = k; return o; }
int main(int argc, char **) { O a = make(1); O c = (argc++, move(a)); int r = c.get(); free(c.p); printf("%d\n", r); }
