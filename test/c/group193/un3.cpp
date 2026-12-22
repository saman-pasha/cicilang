// FLAGS: -w
extern "C" int printf(const char *, ...);
typedef union { int x; char c; int d() { return x * 3; } } TU, *TUP; TU tu = {10}; TUP tp = &tu; typedef union UN { int x; int d() { return x * 5; } } UN2; UN2 un = {2}; typedef union { int a; float b; } PU; PU pu = {7};
namespace n { typedef union { int x; int d() { return x * 7; } } TU; TU t = {3}; } int f(TU t) { return t.d(); }
int main() { TU t = {5}; TU *p = &t; UN v = un; printf("%d %d %d %d %d %d %d %d %d\n", tu.d(), tp->d(), t.d(), p->d(), un.d(), v.d(), pu.a, n::t.d(), f(t)); { typedef union { int x; int d() { return x * 11; } } TU; TU t = {1}; printf("%d\n", t.d()); } int TU = 4; printf("%d %d\n", TU, (int)sizeof(tu)); }
