struct [[deprecated]] O { static int s; static int g(int); typedef int T; enum { A }; int a; O(int); O(); template <class U> static U h(U u); };
namespace [[deprecated]] n { extern int x; struct K { static int s; }; int f(); }
typedef O OT [[deprecated]];
template <class T> struct [[deprecated]] X { static constexpr int s = 1; };
void f(int k) {
  O::s = 1;
  O::g(2);
  O::T t = O::A;
  k = O::s + n::x + n::K::s;
  n::K q; n::f();
  O o(1); O(2); (O(3)); O{4};
  OT ot; OT::g(1);
  k = X<int>::s; X<int> xi;
  O *p = new O; k = sizeof(O); k = (int)sizeof(O::T);
  if (O::A) k = O::h<int>(1);
  O::T (*fp)(int) = O::g; (void)fp; O::T(5);
  k = p->O::a; int O::*mp = &O::a; (void)mp; delete p;
  (O::s) = 3; O::s * k; O::T * kp = 0; (void)kp;
  using n::x; using O2 = O; O2 z;
}
struct Dr : O { using O::a; using O::O; }; struct Dx : X<int> { using X<int>::s; }; X<X<int>> xx; namespace m = n; template <class T> struct Y { X<T> x; typename X<T>::Q *q; }; void h(X<int> a, n::K b); X<int> h2();
