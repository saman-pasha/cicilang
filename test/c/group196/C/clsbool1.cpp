#include <cstdio>
struct I { int v; operator int() const { return v; } }; struct Pt { int *p; operator int *() const { return p; } }; struct Bx { bool b; explicit operator bool() const { return b; } }; struct Dv : I { };
struct Rf { int v; operator int &() { return v; } }; enum E { z, o }; struct En { E e; operator E() const { return e; } }; template <class T> struct Tc { T v; operator T() const { return v; } }; struct Td { int v; template <class T> operator T() const { return T(v); } };
struct Bs { virtual ~Bs() {} operator bool() const { return true; } }; struct Dd : Bs { }; struct Cl { double d; operator double() { return d; } };
int main() { int x = 1; I i0{0}, i1{2}; Pt p0{nullptr}, p1{&x}; Bx b0{false}, b1{true}; Dv d1; d1.v = 3; Rf r1{0}; En e1{o}; Tc<long> t1{4}; Dd dd; Cl c0{0.0}, c1{0.5};
  int n = 0; if (i0) n += 1; if (i1) n += 2; if (p0) n += 4; if (p1) n += 8; if (b0) n += 16; if (b1) n += 32; if (d1) n += 64; if (r1) n += 128; if (e1) n += 256; if (t1) n += 512; if (dd) n += 1024; if (c0) n += 2048; if (c1) n += 4096;
  printf("%d %d %d %d %d %d %d\n", n, !i0, !p1, !b1, !e1, !dd, !c1);
  printf("%d %d %d %d %d\n", i1 && p1, i0 || b1, p0 ? 1 : 2, i1 ? 1 : 2, c1 && t1);
  while (i1) { i1.v--; n++; } for (; r1;) {} do { x++; } while (x < 4 && p1); bool bb = i0; bool bc(p1); bool bd = static_cast<bool>(b1); bool be = (bool)p0; printf("%d %d %d %d %d %d\n", n, x, bb, bc, bd, be);
  auto l = [] { return 1; }; if (+l) printf("l\n"); if (Td{1}) printf("td\n"); }
