// ... a namespace and a class of one name in a path (1.6.214)
extern "C" int printf(const char *, ...);
namespace n { struct n { int k; static int s; static int f() { return s + 1; } struct in { int j; }; }; int n::s = 3; int f() { return 9; } n s = { 4 }; namespace deep { struct deep { static int g() { return 7; } }; int g() { return 8; } } }
int main() { n::n x = { 5 }; n::n::in y = { 6 }; printf("%d %d %d %d %d\n", x.k, n::n::f(), n::f(), n::n::s, y.j); printf("%d %d\n", n::deep::deep::g(), n::deep::g()); }
