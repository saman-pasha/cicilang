#include <cstdio>
#include <utility>
struct Tr { static int live; int id; Tr(int i = 0) : id(i) { live++; } Tr(const Tr &o) : id(o.id + 100) { live++; } Tr(Tr &&o) noexcept : id(o.id) { o.id = -1; live++; } Tr &operator=(const Tr &o) { id = o.id + 1000; return *this; } Tr &operator=(Tr &&o) noexcept { id = o.id; o.id = -2; return *this; } ~Tr() { live--; } };
int Tr::live = 0; struct Pair { Tr a, b; };
Pair mk() { Pair p{Tr(5), 6}; return p; }
int main() { { Pair r{1, 2}; r = mk(); printf("%d %d\n", Tr::live, r.a.id); } printf("%d\n", Tr::live); }
