// Templates' dependent calls of a function declared after them (1.6.71): found by the instance's argument's class, a pointer to
// it, an enumeration and a namespace's class, in a function template and in a class template's member
#include <cstdio>
template <class T> int viaobj(T t) { return later(t); }
template <class T> int viaptr(T t) { return later(t); }
template <class T> int viaenum(T t) { return later(t); }
template <class T> int viens(T t) { return later(t, 1); }
template <class T> struct W { int g(T t) const { return later(t); } };
struct A { int v; };
enum E { e1 = 7 };
namespace n { struct B { int w; }; int later(B b, int k) { return b.w + k; } }
int later(A a) { return a.v; }
int later(A *p) { return p->v + 100; }
int later(E e) { return (int)e; }
int main() { A a{3}; n::B b{20}; W<A> w;
  std::printf("%d %d %d %d %d\n", viaobj(a), viaptr(&a), viaenum(e1), viens(b), w.g(A{5})); return 0; }
