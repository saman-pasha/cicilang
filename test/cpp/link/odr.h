// A HEADER'S INLINE FUNCTIONS WITH STATIC LOCALS AND CLOSURES (1.6.155), built by clang++ in odr_helper.cpp and by cicilang++ in
// odr_main.cpp: each static local one object in the program, each closure one definition
#include <cstdio>
struct G { int k; G(int a) : k(a) { std::printf("G%d\n", a); } };
inline int next() { static int c = 0; return ++c; }
inline int twice() { auto l = [](int x) { static int k = 0; k += x; return k; }; return l(2); }
inline G &gg() { static G g(7); return g; }
inline int two() { static int c = 0; int r; { static int c = 10; r = ++c; } return r * 10 + ++c; }
template <class T> T tg(T t) { static T s = t; return s; }
