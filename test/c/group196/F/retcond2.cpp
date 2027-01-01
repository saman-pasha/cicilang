#include <cstdio>
#include <utility>
struct Tr { static int live; int id; Tr(int i = 0) : id(i) { live++; } Tr(const Tr &o) : id(o.id + 100) { live++; } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; live++; } Tr &operator=(const Tr &o) { id = o.id + 1000; return *this; } Tr &operator=(Tr &&o) noexcept { id = o.id; o.id = -2; return *this; } ~Tr() { live--; } };
int Tr::live = 0; struct Pair { Tr a, b; };
Tr h(bool c, Tr &a, Tr &b) { return c ? a : b; } Tr h2(bool c, Tr *a) { return c ? *a : a[1]; } Tr gl(4); Tr h3(bool c) { return c ? gl : gl; } Tr h4(int k) { Tr a(1); return k++, a; }
int main() { { Tr x(1), y(2); Tr d = h(false, x, y); printf("%d %d\n", d.id, Tr::live); Tr z[2] = {3, 4}; printf("%d %d %d\n", h2(true, z).id, h3(true).id, h4(1).id); printf("%d\n", Tr::live); } printf("%d\n", Tr::live); }
