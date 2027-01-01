namespace n {
struct A { int j; }; struct B { int *z; }; enum class E { q }; template <class T> struct V { T t; };
void k(B &);
void h(A &a, B b, V<A> v, E e, A *p) {
  int x = a;
  b = a;
  k(a);
  B *pb = p;
  int y = e;
  a.zz = 1;
  p = pb;
  a();
  a + b;
  A c = b;
  int *q = p;
  const A d = {1}; d.j = 2;
}
A ff() { return 1; }
struct C { A a; void m() { int i = a; B *z = &a; } };
}
void g(n::A &a, n::B &b) { a = b; int x = a; n::B *z = &a; }

