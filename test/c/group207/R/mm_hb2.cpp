// 1.6.255: a bit-field past its type's bits lies as the largest integer type of no more bits, whatever the packing
#include <cstdio>
#include <cstring>
struct A { char a : 3; int b : 46; char c; };
struct B { unsigned long long a : 10; long b : 106; unsigned c; } __attribute__((packed));
#pragma pack(1)
struct C { short a : 4; int b : 44; char c; };
#pragma pack()
union U { long a : 9; unsigned short b : 29; char c; } __attribute__((packed));
template <class T> void p(const char *n, T &t) { unsigned char *q = (unsigned char *) &t; std::printf("%s %d %d:", n, (int) sizeof t, (int) alignof(T)); for (unsigned i = 0; i < sizeof t; i++) std::printf(" %02x", q[i]); std::printf("\n"); }
int main() { A a; std::memset(&a, 0, sizeof a); a.a = 2; a.b = -1234; a.c = 9; p("A", a); B b; std::memset(&b, 0, sizeof b); b.a = 1000; b.b = -77; b.c = 5; p("B", b);
  C c; std::memset(&c, 0, sizeof c); c.a = 7; c.b = 123456; c.c = 1; p("C", c); std::printf("%d %d %d %ld %d\n", (int) sizeof(U), (int) alignof(U), a.b, (long) b.b, c.b); }
