#include <cstdio>
namespace n1 {
template <class D> struct V { explicit operator bool() const { return true; } D &self() { return static_cast<D &>(*this); } const D &cself() const { return static_cast<const D &>(*this); } int f() { return self().k + cself().k; } };
struct G : V<G> { int k = 4; };
int go() { G g; return g.f(); }
}
namespace n2 {
template <class D> struct V { operator int() const { return 1; } D &self() { return static_cast<D &>(*this); } int f() { return self().k; } };
struct G : V<G> { int k = 4; G() { } G(int z) : k(z) { } };
int go() { G g; return g.f(); }
}
namespace n3 {
template <class D> struct V { explicit operator bool() const { return true; } template <class E = D> int f() { return self().k; } private: D &self() { return static_cast<D &>(*this); } };
struct G : V<G> { int k = 4; };
int go() { G g; return g.f(); }
}
namespace n4 {
template <class D> struct V { explicit operator bool() const { return true; } D &&self() && { return static_cast<D &&>(*this); } };
struct G : V<G> { int k = 4; };
int go() { return G().self().k; }
}
namespace n5 {
template <class D> struct V { template <class E = D> explicit operator bool() const requires requires(E &t) { t.k; } { return true; } D &self() { return static_cast<D &>(*this); } int f() { return self().k; } };
struct G : V<G> { int k = 4; }; struct B2 { explicit operator bool() const { return true; } template <class T = int> explicit operator T() const { return 7; } }; struct D2 : B2 { int z = 5; };
int go() { G g; D2 d; B2 &b = d; return g.f() * 10 + static_cast<D2 &>(b).z + static_cast<int>(b) + (bool)g; }
}
namespace n6 {
template <class T> struct D { typedef unsigned long size_type; template <class B, class S> int ins(int p, B f, S s, size_type n) { return ins(p, n, f, f + n); } template <class B> int ins(int p, size_type n, B f, B l) { return n * 10 + (l - f); } };
int go() { int a[2] = { 1, 2 }; return D<int>().ins(1, a, a + 2, 2); }
}
namespace n7 {
typedef unsigned long size_type; template <class B> int ins(int p, size_type n, B f, B l) { return n * 10 + (l - f); } template <class B, class S> int ins(int p, B f, S s, size_type n) { return ins(p, n, f, f + n); }
int go() { int a[2] = { 1, 2 }; return ins(1, a, a + 2, 2); }
}
namespace n8 {
template <class T> struct D { typedef unsigned long size_type; template <class B, class S> int ins(int p, B f, S s, size_type n); template <class B> int ins(int p, size_type n, B f, B l); };
template <class T> template <class B, class S> int D<T>::ins(int p, B f, S, size_type n) { return ins(p, n, f, f + n); } template <class T> template <class B> int D<T>::ins(int p, size_type n, B f, B l) { return n * 10 + (l - f); }
int go() { int a[2] = { 1, 2 }; return D<int>().ins(1, a, a + 2, 2); }
}
namespace n9 {
template <class B, class S> int ins(int p, B f, S s, unsigned long n); template <class B> int ins(int p, B f, B l, unsigned long n) { return n * 10 + (l - f); }
template <class B, class S> int ins(int p, B f, S, unsigned long n) { return ins(p, f, f + n, n) + 1; }
int go() { int a[2] = { 1, 2 }; return ins(1, a, 0, 2); }
}
namespace n10 {
template <class T> struct D { template <class B, class S> int ins(int p, B f, S s, unsigned long n); template <class B> int ins(int p, B f, B l, unsigned long n); };
template <class T> template <class B, class S> int D<T>::ins(int p, B f, S, unsigned long n) { return ins(p, f, f + n, n) + 1; } template <class T> template <class B> int D<T>::ins(int p, B f, B l, unsigned long n) { return n * 10 + (l - f); }
int go() { int a[2] = { 1, 2 }; return D<int>().ins(1, a, 0, 2); }
}
namespace n11 {
template <class T> struct D { typedef int ci; typedef unsigned long size_type; template <class B, class S> ci ins(ci p, B f, S, size_type n) { return ins(p, f, f + n, n) + 1; } template <class B> ci ins(ci p, B f, B l, size_type n) { return n * 10 + (l - f); } };
int go() { int a[2] = { 1, 2 }; return D<int>().ins(1, a, 0, 2); }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
  printf(" = %d\n", n9::go());
  printf(" = %d\n", n10::go());
  printf(" = %d\n", n11::go());
}
