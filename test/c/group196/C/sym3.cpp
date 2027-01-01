#include <dlfcn.h>
#include <cstdio>
struct __attribute__((visibility("hidden"))) H { int f(); static int s; virtual int v(); H(); virtual ~H(); };
int H::f() { return 1; } int H::s = 1; int H::v() { return 2; } H::H() {} H::~H() {}
struct P { __attribute__((visibility("hidden"))) int f(); int g(); virtual int v(); }; int P::f() { return 1; } int P::g() { return f(); } int P::v() { return 1; }
namespace [[gnu::visibility("hidden")]] nh { int f() { return 1; } int o = 1; }
#pragma GCC visibility push(hidden)
struct Q { int f(); }; int Q::f() { return 1; }
namespace m { int mo; int mf() { return 1; } }
#pragma GCC visibility pop
int ff() { return 1; }
template <class T> struct TT { int f(T) { return 1; } };
template struct TT<int>;
template <class T> __attribute__((visibility("hidden"))) int tf(T) { return 1; }
template int tf<int>(int);
[[gnu::visibility("hidden")]] int bf() { return 1; }
[[clang::internal_linkage]] int ilk() { return 1; }
#define S(N) std::printf(N " %d\n", dlsym(RTLD_DEFAULT, N) != nullptr)
int main() { H h; P p; Q q; S("_ZN1H1fEv"); S("_ZN1H1sE"); S("_ZN1H1vEv"); S("_ZN1HC1Ev"); S("_ZN1HD1Ev"); S("_ZTV1H"); S("_ZTI1H"); S("_ZN1P1fEv"); S("_ZN1P1gEv"); S("_ZTV1P");
    S("_ZN2nh1fEv"); S("_ZN2nh1oE"); S("_ZN1Q1fEv"); S("_ZN1m2moE"); S("_ZN1m2mfEv"); S("_Z2ffv"); S("_ZN2TTIiE1fEi"); S("_Z2tfIiEiT_"); S("_Z2bfv"); S("_Z3ilkv");
    return h.f() + p.g() + q.f() + bf() + nh::f() + m::mf() + ilk() + tf(1) - 8; }
