#include <cstdio>
#include <utility>
struct Tr { static int live; int id; Tr(int i = 0) : id(i) { live++; } Tr(const Tr &o) : id(o.id + 100) { live++; } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; live++; } Tr &operator=(const Tr &o) { id = o.id + 1000; return *this; } Tr &operator=(Tr &&o) noexcept { id = o.id; o.id = -2; return *this; } ~Tr() { live--; } };
int Tr::live = 0; struct Pair { Tr a, b; };
Tr h(bool c) { Tr a(1), b(2); return c ? a : b; }
int main() { { Tr d = h(true); printf("%d %d\n", d.id, Tr::live); h(false); } printf("%d\n", Tr::live); }
