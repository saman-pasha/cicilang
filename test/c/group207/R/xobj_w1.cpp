extern "C" int printf(const char *, ...);
struct V1 { int k; int f(this V1 &s) { return 1; } int h(this V1 &&s) { return 1; } int c(this const V1 &s) { return 1; } int v(this V1 s) { return 1; } int r(this const V1 &&s) { return 1; } };
int go1() { const V1 v{}; V1 w{}; v.f(); V1{}.f(); w.h(); v.h(); V1{}.h(); v.c(); w.c(); V1{}.c(); v.v(); w.v(); V1{}.v(); w.r(); v.r(); V1{}.r(); return 0; }
struct V2 { int k; int f(this V2 &s) { return 1; } int f(this const V2 &s) { return 2; } int f(this V2 &&s) { return 3; } int g(this V2 &s, int) { return 1; } int g(this V2 &&s, int) { return 2; } };
int go2() { const V2 v{}; V2 w{}; printf("%d %d %d %d %d\n", w.f(), v.f(), V2{}.f(), w.g(1), V2{}.g(1)); v.g(1); return 0; }
struct V3 { int k; bool operator!(this V3 &s) { return 1; } V3 &operator++(this V3 &s) { return s; } int operator[](this V3 &s, int i) { return i; } int operator()(this V3 &s, int i) { return i; } V3 *operator->(this V3 &s) { return &s; } operator int(this V3 &s) { return 1; } int operator+(this V3 &&s, int i) { return i; } };
int go3() { const V3 v{}; V3 w{}; !v; ++v; v[1]; v(1); v->k; int i = v; w + 1; V3{} + 1; !V3{}; V3{}[1]; V3{}(1); return 0; }
struct V4 { int k; int f(this V4 &s) { return 1; } template <class T> int g(this V4 &s, T a) { return 1; } int h(this V4 &&s) { return 1; } int m(this const V4 &s, int *p) { return 1; } template <class S> int t(this S &s, int *p) { return 1; } };
int go4() { const V4 v{}; V4 w{}; v.f(); v.g(1); w.h(); v.h(); w.m(1); v.m(1); w.t(1); V4{}.t(nullptr); V4{}.f(); return 0; }
int main() { return 0; }
