extern "C" int printf(const char *, ...);
struct V { int k; int f(this V &s); int g(this V &&s, int a); int h(this const V &s); int b(this V s); template <class S> int t(this S &&s, int a) { return s.k + a; } operator int(this const V &s); int operator+(this V a, V b); };
namespace n { struct W { int k; int f(this W &s, V v); }; }
int V::f(this V &s) { return s.k; }
int V::g(this V &&s, int a) { return s.k + a; }
int V::h(this const V &s) { return s.k + 100; }
int V::b(this V s) { return s.k + 200; }
V::operator int(this const V &s) { return s.k + 300; }
int V::operator+(this V a, V b) { return a.k * b.k; }
int n::W::f(this W &s, V v) { return s.k - v.k; }
extern "C" { int cf(V &) __asm__("_ZNH1V1fERS_"); int cg(V &&, int) __asm__("_ZNH1V1gEOS_i"); int ch(const V &) __asm__("_ZNH1V1hERKS_"); int cb(V) __asm__("_ZNH1V1bES_"); int cc(const V &) __asm__("_ZNH1VcviERKS_"); int cp(V, V) __asm__("_ZNH1VplES_S_"); int cw(n::W &, V) __asm__("_ZNH1n1W1fERS0_1V"); }
int main() { V v{7}; n::W w{10}; printf("%d %d %d %d %d %d %d\n", cf(v), cg((V &&)v, 1), ch(v), cb(v), cc(v), cp(v, v), cw(w, v)); return v.t(1) - 8; }
