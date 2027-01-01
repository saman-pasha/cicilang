
#include <plainfn.h>
template <int N> struct T { int v[N]; };
constexpr int bad(int a) { return 1 / a; } int fr(int x) { return x; }
T<bad(0)> t;
