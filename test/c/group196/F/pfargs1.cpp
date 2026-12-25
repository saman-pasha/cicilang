// a template argument in __PRETTY_FUNCTION__ by its canonical type (1.6.214)
extern "C" int puts(const char *);
namespace n { struct A {}; enum E { e }; enum class S { s }; typedef A B; template <class T> struct V { T t; void m() { puts(__PRETTY_FUNCTION__); } }; struct D { struct I {}; }; 
template <class T> void f(T) { puts(__PRETTY_FUNCTION__); } template <E x> struct Q { void m() { puts(__PRETTY_FUNCTION__); } }; void z() { V<A> v; v.m(); f(A()); } }
namespace { struct H {}; }
struct C {}; template <class T> struct W { T t; void m() { puts(__PRETTY_FUNCTION__); } }; template <class T, class U = n::A> struct Y { void m() { puts(__PRETTY_FUNCTION__); } };
int main() { n::V<n::A>().m(); n::V<C>().m(); W<n::A>().m(); W<n::V<n::A>>().m(); W<n::E>().m(); W<n::S>().m(); W<n::B>().m(); W<n::D::I>().m(); W<n::A *>().m(); W<H>().m(); n::f(n::A()); n::f(n::V<n::A>()); n::f(n::e); n::z(); Y<n::A>().m(); Y<n::B, n::D>().m(); Y<int, n::A>().m(); n::Q<n::e>().m(); W<n::A(*)(n::A &)>().m(); W<n::A[3]>().m(); }
