// ... and over each other (1.6.214)
extern "C" int printf(const char *, ...);
struct O { struct I; I *p = nullptr; int g(); struct K { int z = 2; }; typedef int T; enum E { e = 4 }; static const int n = 3; }; struct O::I { T t = e; K k; int a[n]; O *back; int h() { return t + k.z + (int)(sizeof a / sizeof a[0]); } }; int O::g() { I i; return i.h(); }
struct M { struct A; struct B { A *a; }; A *mk(); B b; }; struct M::A { B b; M *m; int v = 6; }; M::A *M::mk() { static A a; return &a; }
int main() { O o; O::I i; M m; printf("%d %d %d\n", o.g(), i.h(), m.mk()->v); }
