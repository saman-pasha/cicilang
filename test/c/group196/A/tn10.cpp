#include <cstdio>
namespace far { int deep = 4; enum { inside = 6 }; typedef int ti; namespace in { int most = 2; } extern "C++" { int lk = 9; } }
namespace v = far; namespace z { using namespace far; int zz = 1; }
extern "C++" { namespace lnk { int q2 = 7; } }
template <class T> int a() { using namespace far; return inside + deep + lk; }
template <class T> int b() { using namespace far::in; return most; }
template <class T> int c() { { using namespace far; { return [&] { return deep; }(); } } }
template <class T> int d() { using namespace v; return deep; }
template <class T> int e() { using namespace z; return deep + zz; }
template <class T> int f() { using namespace lnk; return q2; }
template <class T> struct S { int m() { using namespace far; return deep; } template <class U> int k() { using namespace far::in; return most; } };
namespace ow { template <class T> int g() { using namespace far; return deep; } }
int main() { std::printf("%d %d %d %d %d %d %d %d %d\n", a<int>(), b<int>(), c<int>(), d<int>(), e<int>(), f<int>(), S<int>().m(), S<int>().k<int>(), ow::g<int>()); }
