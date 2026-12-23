// the implicit copy and move assignment by their Itanium symbols, called through asm labels (1.6.196)
extern "C" int printf(const char *, ...);
struct M { int a; M(int k = 0) : a(k) {} M(const M &) = default; M &operator=(const M &o) { a = o.a + 1; return *this; } M &operator=(M &&o) { a = o.a + 100; return *this; } }; struct I { M m; int b; }; namespace n { struct J { M v[2]; ~J() {} }; }
I &ic(I *, const I &) __asm__("_ZN1IaSERKS_"); I &im(I *, I &&) __asm__("_ZN1IaSEOS_"); n::J &jc(n::J *, const n::J &) __asm__("_ZN1n1JaSERKS0_");
int main() { I x, y; y.m.a = 5; y.b = 6; x = y; x = static_cast<I &&>(y); n::J j, k; k.v[1].a = 7; j = k; I z; ic(&z, y); int a = z.m.a; im(&z, static_cast<I &&>(y)); jc(&j, k); printf("%d %d %d %d\n", a, z.m.a, z.b, j.v[1].a); return 0; }
