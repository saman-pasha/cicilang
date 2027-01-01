// unnamed1.cpp's second unit
#include <cstdio>
struct { int a; int g() { return a * 2; } } cfg = { 11 }; namespace n { struct { int v; } o = { 12 }; } enum { A, B } en = A; union { int i; float f; } un = { 15 }; struct { int k; } arr[2] = { { 3 }, { 14 } }; typedef struct { int z; } *PZ; PZ pz = nullptr;
namespace { struct H { int h; }; } H hh = { 16 }; auto lam = [](int x) { return x + 11; }; template<class X> struct W { X x; }; W<H> wh = { { 17 } }; W<decltype(cfg)> wc = { cfg };

int other() { std::printf("%d %d %d %d %d %d %d %d %d %d\n", cfg.g(), n::o.v, en, un.i, arr[1].k, pz == nullptr, hh.h, lam(1), wh.x.h, wc.x.a); return 0; }
