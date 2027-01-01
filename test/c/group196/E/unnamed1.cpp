// an object of a type with no linkage is its unit's own, and an unnamed class's members too (1.6.196): two units of one name each
#include <cstdio>
struct { int a; int g() { return a; } } cfg = { 1 }; namespace n { struct { int v; } o = { 2 }; } enum { A, B } en = B; union { int i; float f; } un = { 5 }; struct { int k; } arr[2] = { { 3 }, { 4 } }; typedef struct { int z; } *PZ; PZ pz = nullptr;
namespace { struct H { int h; }; } H hh = { 6 }; auto lam = [](int x) { return x + 1; }; template<class X> struct W { X x; }; W<H> wh = { { 7 } }; W<decltype(cfg)> wc = { cfg };
int other();
int main() { std::printf("%d %d %d %d %d %d %d %d %d %d\n", cfg.g(), n::o.v, en, un.i, arr[1].k, pz == nullptr, hh.h, lam(1), wh.x.h, wc.x.a); return other(); }
