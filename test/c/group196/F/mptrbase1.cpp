extern "C" int printf(const char *, ...);
template <class T, class U> struct same { static const bool v = false; }; template <class T> struct same<T, T> { static const bool v = true; };
struct A { int a = 1; int fa() { return a; } }; struct B { int b = 2; int fb() { return b; } virtual int vb() { return 20; } virtual ~B() {} }; struct D : A, B { int d = 3; int fd() { return d; } int vb() override { return 30; } };
struct P { int p = 7; }; struct Q { char c = 'q'; int q = 8; }; struct R : P, Q { int r = 9; };
template <class T, class C> int rd(T C::*m, C &o) { return o.*m; }
template <int D::*M> int tm(D &d) { return d.*M; }
template <class C> const char *nm(int C::*) { return __PRETTY_FUNCTION__; }
int use(int D::*m, D &d) { return d.*m; }
int D::*gm = &B::b; int B::*gb = &D::b; int (D::*gf)() = &B::fb;
int main() {
  D d; R r; int D::*p = &B::b; int D::*p2 = &D::b; auto p3 = &D::b; int D::*p4 = &D::a; int D::*p5 = &D::d; int B::*p6 = &D::b;
  printf("%d %d %d %d %d %d\n", d.*p, d.*p2, d.*p3, d.*p4, d.*p5, d.*p6);
  printf("%d %d %d\n", same<decltype(&D::b), int B::*>::v, same<decltype(&D::d), int D::*>::v, same<decltype(p3), int D::*>::v);
  int (D::*f)() = &B::fb; int (D::*f2)() = &D::fb; auto f3 = &D::fb; int (D::*f4)() = &B::vb;
  printf("%d %d %d %d\n", (d.*f)(), (d.*f2)(), (d.*f3)(), (d.*f4)());
  int R::*q = &R::q; int R::*q2 = &Q::q; int R::*q3 = &P::p; printf("%d %d %d %d\n", r.*q, r.*q2, r.*q3, r.*&R::q);
  d.*p = 40; (&d)->*p4 = 41; printf("%d %d\n", d.b, d.a); printf("%d %d\n", use(&D::b, d), use(&B::b, d));
  printf("%d %d %d %d\n", d.*gm, d.*gb, (d.*gf)(), p == p2); printf("%s\n%s\n", nm(&D::b), nm(&R::r));
  int D::*n = nullptr; int B::*nb = nullptr; n = nb; printf("%d %d\n", n == nullptr, !nb); n = &B::b; printf("%d\n", n != nullptr);
  int D::*c = static_cast<int D::*>(&B::b); int B::*back = static_cast<int B::*>(c); printf("%d %d\n", d.*c, static_cast<B &>(d).*back);
}
