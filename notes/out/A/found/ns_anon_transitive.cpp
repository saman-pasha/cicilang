#include <cstdio>
namespace q { int qa = 1; int qf(int x) { return x; } enum { qe = 3 }; namespace { int qh = 4; } inline namespace qi { int qj = 5; } }
namespace o { using namespace q; int oa = 2; }
using namespace o;
template <class T> int f1(T t) { return qa + qf(1) + qe + qh + qj + oa + (int)t; }
namespace p { template <class T> int f2(T t) { return qa + qf(1) + qe + qh + qj + oa + (int)t; } template <class T> struct S { int g() { return qa + qe + qh + qf(2); } }; }
namespace r { using namespace q; namespace s { template <class T> int f3(T t) { return qa + qf(1) + qe + qh + qj + (int)t; } } }
namespace u { using q::qa; using q::qf; template <class T> int f4(T t) { return qa + qf(1) + (int)t; } }
namespace w = q; template <class T> int f5(T t) { return w::qa + (int)t; }
namespace { namespace deep { int dd = 6; } using namespace deep; } template <class T> int f6(T t) { return dd + (int)t; }
int main() { printf("%d %d %d %d %d %d %d\n", f1(1), p::f2(1), p::S<int>().g(), r::s::f3(1), u::f4(1), f5(1), f6(1)); }
