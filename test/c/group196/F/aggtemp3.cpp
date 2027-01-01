#include <cstdio>
struct D { int v; ~D() { printf("-%d ", v); } };
struct A { D d; int k; };
int main() { A x{D{40}, 2}; A y = {D{41}, 3}; printf("%d %d\n", x.d.v, y.d.v); }
