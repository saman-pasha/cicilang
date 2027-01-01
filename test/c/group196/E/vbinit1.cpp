extern "C" int printf(const char *, ...);
struct Base { int z; };
template <class T> struct TB { T b; TB(T x) : b(x) {} TB() : b(1) {} };
namespace a { struct Base { int b = 1; Base() = default; explicit Base(int x) : b(x) {} }; 
  struct L : virtual Base, virtual TB<int> { int l = 2; }; struct R : virtual Base { int r = 3; };
  struct D : L, R { int d = 5; D() : TB<int>(6), Base(9) {} }; 
  struct D2 : L, R { int d = 5; D2() : TB(8), Base{10} {} }; 
  namespace { struct V { int v; V(int a) : v(a) {} V() : v(0) {} }; } struct W : virtual V { W() : V(3) {} }; struct X : W { X() : V(4) {} }; }
struct Y : a::X { Y() : V(5) {} };
int main() { a::D d; a::D2 e; a::X x; Y y; printf("%d %d %d %d %d %d\n", d.Base::b, d.TB<int>::b, e.Base::b, e.TB<int>::b, x.v, y.v); }
