// ... in the notes of the implicit operators and constructors (1.6.214)
namespace n { struct A {}; template <class T> struct V { T t; }; struct B {}; void f(V<A> v, B b) { v = b; } }
int g1() { n::V<n::A> v; v = 1; n::B b; b = 2; }
namespace m { struct A {}; template <class T> struct V { T t; };  }
void f2(m::V<m::A>);
int g2() { m::V<m::A> v; f2(1); m::V<m::A> w = 2; }
