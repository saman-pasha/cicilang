// (1.6.218) names that a base, an enclosing class, a namespace and a template declare, in the bodies of templates' functions, one defined out of its class
#include <vector>
struct B { typedef int bt; struct In { int q; }; enum E { E1 }; using al = long; };
template <class T> struct D : B { int f() { bt x = 1; In i{2}; E e = E1; al l = 3; return x + i.q + e + l; } int g(); };
template <class T> int D<T>::g() { bt x = 1; In i{2}; al l = 3; return x + i.q + l; }
struct O { typedef short sh; template <class U> struct N { int h() { sh s = 4; return s; } }; template <class U> int m(U) { sh z = 5; return z; } struct P { int k() { sh s = 6; return s; } }; };
namespace n { typedef int ni; template <class T> int nf() { ni a = 1; return a; } namespace in { template <class T> struct Z { int z() { ni b = 2; return b; } }; } }
using namespace n; template <class T> int us() { ni c = 3; typedef T tt; tt d = 4; struct loc { tt e; }; loc l{5}; std::vector<tt> v; auto w = v; return c + d + l.e; }
template <class T> struct G { struct In2 { int r; }; typedef In2 it; it mk() { it x{7}; In2 y{8}; return x; } friend int fr(G) { return 9; } template <class V> V tm() { it x{1}; V v{}; return v; } };
int main() { D<int> d; O::N<int> on; O o; O::P p; G<int> g; return d.f() + d.g() + on.h() + o.m(1) + p.k() + nf<int>() + in::Z<int>().z() + us<int>() + g.mk().r + fr(g) + g.tm<int>(); }
