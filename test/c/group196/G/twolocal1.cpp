extern "C" int printf(const char *, ...);
#include <typeinfo>
template <class T> int cnt() { static int n; return ++n; }
#define TW(x) do { struct M { int v; int up() { static int n; return n += v; } } m = { x }; r += m.up(); } while (0)
int main() { int r = 0; { struct S { static int &n() { static int k = 0; return k; } }; r += ++S::n(); } { struct S { static int &n() { static int k = 0; return k; } }; r += ++S::n() * 10; } printf("%d\n", r);
 TW(1); TW(1); TW(1); printf("%d\n", r); { struct P { int a; } p = { 1 }; r += cnt<P>() + p.a; } { struct P { int a; } p = { 2 }; r += cnt<P>() * 10 + p.a; } printf("%d\n", r);
 for (int i = 0; i < 2; i++) { { struct { int a; int f() { static int n = 5; return ++n; } } p; r += p.f(); } { struct { int a; int f() { static int n = 5; return ++n; } } p; r += 100 * p.f(); } } printf("%d\n", r);
 const char *a, *b; { struct Q { int a; }; a = typeid(Q).name(); } { struct Q { int a; }; b = typeid(Q).name(); } printf("%s %s\n", a, b); }
