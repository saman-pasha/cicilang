// a template argument in __PRETTY_FUNCTION__ by its canonical type (1.6.214)
extern "C" int puts(const char *);
#define P puts(__PRETTY_FUNCTION__)
#include <cstddef>
typedef struct { int i; } An; typedef int I; typedef const int CI; typedef int Ar[3]; typedef int Fn(int, I); typedef enum { q } En; struct S { enum E { z }; typedef int J; struct K {}; union U { int i; }; };
namespace a { namespace b { struct X {}; template <class T> struct Z { struct In {}; enum F { f0 }; }; } inline namespace v1 { struct Y {}; } using b::X; using namespace b; }
template <class T> struct W { void m() { P; } template <class U> void g() { P; } };
template <class... T> void f() { P; }
template <a::b::X *p> void g() { P; } a::b::X gx; template <S::E e> void h() { P; } template <class T, T... v> void k() { P; }
int main() { W<An>().m(); W<I>().m(); W<CI>().m(); W<Ar>().m(); W<Fn>().m(); W<Fn *>().m(); W<En>().m(); W<S::E>().m(); W<S::J>().m(); W<S::K>().m(); W<S::U>().m(); W<a::X>().m(); W<a::Y>().m(); W<a::Z<int>::In>().m(); W<a::Z<int>::F>().m();
 W<const a::X>().m(); W<const a::X *const>().m(); W<a::X &>().m(); W<size_t>().m(); W<int (&)[3]>().m(); W<int *[3]>().m(); W<const int[2][3]>().m(); W<int a::X::*>().m(); W<int (S::*)(a::X)>().m(); W<int (S::*)(a::X) const>().m(); W<a::X()>().m(); W<void (*)(...)>().m();
 f<a::X, I, W<a::X>>(); f<>(); g<&gx>(); h<S::z>(); k<S::E, S::z>(); W<int>().g<a::X>(); W<a::X>().g<a::Y>(); W<decltype(nullptr)>().m(); W<const volatile a::X>().m(); }
