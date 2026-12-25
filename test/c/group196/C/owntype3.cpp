// 1.6.214: a type of the class under sizeof in a member function's enumeration, a lambda's, beside a block's own type
extern "C" int printf(const char *, ...);
struct S { double v; }; typedef double L; struct A { struct S { int v; }; typedef char L; int g() { enum { E2 = sizeof(S), E3 = sizeof(L) }; enum K { k = alignof(S) } x = k; int a[E2]; return E2 * 1000 + E3 * 100 + x * 10 + sizeof(a) / 4; } int h() { typedef short L; struct S { char c[3]; }; enum { E2 = sizeof(S), E3 = sizeof(L) }; return E2 * 10 + E3; } int l() { auto f = [] { enum { q = sizeof(S) }; return (int)q; }; return f(); } };
template <class T> struct G { struct S { T v; }; int g() { enum { E = sizeof(S) }; static const int z = sizeof(S); return E * 10 + z; } }; int f() { enum { E = sizeof(S), F = sizeof(L) }; return E * 10 + F; }
int main() { A a; G<short> b; printf("%d %d %d %d %d\n", a.g(), a.h(), a.l(), b.g(), f()); return 0; }
