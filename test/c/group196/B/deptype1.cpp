// uses of a deprecated class (1.6.196)
struct [[deprecated("msg")]] A {
  int a;
  A();
  A(int);
  A(const A &);
  ~A();
  A *self();
  static A mk();
  int m(A x);
  operator int();
  A &operator=(const A &);
};
A::A() : a(0) {}
A::A(int v) : a(v) {}
A::A(const A &o) : a(o.a) {}
A::~A() {}
A *A::self() { return this; }
int A::m(A x) { return x.a; }
struct A;
class A;
struct A *ap;
struct D : A {
  A f;
  A g(A);
  D() : A(1), f(2) {}
};
typedef A TA;
using UA = A;
A ga;
A ga1, ga2;
extern A ge;
A fn(A, A *);
A fn(A x, A *y) { A z = x; return A(3); }
template <class T> struct W { T t; A w; };
template <class T> T tf(T t) { A loc; return t; }
W<A> wa;
int main() {
  A x;
  A *p = new A(2);
  p->m(A{1});
  int s = sizeof(A);
  s += alignof(A);
  (void)static_cast<A *>(nullptr);
  A::mk();
  auto l = [](A q) { return q.a; };
  s += tf(3);
  s += tf<A>(3).a;
  delete p;
  A arr[2] = {A(1), 2};
  try { throw A(1); } catch (A &e) { }
  for (A i; i.a < 0;) { A j; }
  if (A k = A(1)) { }
  x.self()->a = 1;
  x.A::m(x);
  return s;
}
namespace n { struct [[deprecated]] B { int b; }; B nb; }
n::B b1;
using n::B;
B b2;
[[deprecated]] void df() { A in; }
struct [[deprecated]] C2 { A in2; };
