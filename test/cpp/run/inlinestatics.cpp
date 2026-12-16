// STATIC LOCALS OF FUNCTIONS THAT OTHER UNITS MAY HOLD (1.6.155): an inline function's, a member's defined in its class, a
// template instance's and a closure's of an inline function, two of one name in one function, one initialized at run time
// under its guard -- each one object, clang++'s local name, linkonce_odr
#include <cstdio>
struct G { int k; G(int a) : k(a) { std::printf("G%d\n", a); } };
inline int next() { static int c = 0; return ++c; }
inline int twice() { auto l = [](int x) { static int k = 0; k += x; return k; }; return l(2); }
inline G &gg() { static G g(7); return g; }
inline int two() { static int c = 0; { static int c = 10; ++c; } return ++c; }
struct Q { int n() { static int c = 0; { static int c = 5; c++; } return ++c; } };
template <class T> T tg(T t) { static T s = t; return s; }
template <int N> int twoT() { static int c = N; int r; { static int c = 10; r = ++c; } return r * 10 + ++c; }
int main() {
    Q q; next(); twice(); gg(); two(); q.n();
    std::printf("%d %d %d %d %d %d %g\n", next(), twice(), gg().k, two(), q.n(), tg(1) + tg(5), tg(2.5));
    twoT<0>(); std::printf("%d %d\n", twoT<0>(), twoT<5>());
    return 0;
}
