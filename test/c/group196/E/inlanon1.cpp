// an unnamed namespace in an inline one: its names are the enclosing namespace's too
extern "C" int printf(const char *, ...);
namespace w { inline namespace v4 { namespace { struct S4 { int k; int g() { return k; } }; int f4() { return 4; } } } int u() { S4 s{3}; return s.g() + f4(); } }
namespace w { int u2() { S4 s{5}; return s.g() + f4(); } namespace in { int u3() { S4 s{6}; return s.g() + f4(); } } }
inline namespace top { namespace { struct S5 { int k; }; enum { e5 = 50 }; } }
int main() { S5 s{9}; printf("%d %d %d %d %d\n", w::u(), w::u2(), w::in::u3(), s.k + e5, w::f4()); }
