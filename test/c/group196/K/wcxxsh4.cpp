struct A { int x, y; A(int x, int y) : x(x) { this->y = y; } A(int x) : x(x) { x = 3; } };
void t() { typedef long T; { typedef int T; T x = 1; (void)x; } using U = int; { using U = char; U y = 1; (void)y; } }
struct M { typedef int T; void f() { typedef long T; T x = 1; (void)x; } };
template <class T, int N, class... Ts> struct G { T v; T get(T v) { return v; } struct I { int a; int g(int a) { return a; } }; };
namespace n { struct A { int k; int f(int k) { return k; } }; namespace { struct Z { int k; int f(int k) { return k; } }; } }
