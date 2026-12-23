// a using-directive is transitive (1.6.201; [namespace.udir]/4)
#include <cstdio>
namespace q { int qa = 1; int x = 10; namespace { int qh = 4; int qg(int k) { return k + 8; } struct S { int v; }; enum { E = 6 }; } }
namespace z { int x = 20; int qh = 21; struct S { int w; }; }
namespace o { using namespace q; int oa = 2; }
namespace p { namespace in { int x = 30; int pv = 31; } using namespace in; }
namespace dir { using namespace o; }
int f() { using namespace o; S s = { qh }; return s.v + x + qg(1) + E; }
int g() { using namespace p; return x + pv + p::x; }
int h() { using namespace dir; return qa + oa + x; }
int i() { using namespace z; S s = { qh }; return s.w + x; }
int j() { return o::x + o::qh + dir::qh + dir::oa; }
namespace { namespace deep { int dd = 6; } using namespace deep; }
using namespace dir;
template <class T> int k(T t) { return qa + qh + qg(2) + oa + dd + (int) t; }
int main() { printf("%d %d %d %d %d %d %d\n", f(), g(), h(), i(), j(), k(1), qh + E); return 0; }
