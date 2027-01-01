extern "C" int printf(const char *, ...);
template <class T> struct Count { static int n; Count() { ++n; } Count(const Count &) { n += 10; } Count &operator=(const Count &) { n += 100; return *this; } ~Count() { --n; } };
template <class T> int Count<T>::n = 0;
struct M { int m = 1; };
struct A : M, Count<A> { int a = 2; };
struct B : M, Count<B> { int b; B(int k) : b(k) {} };
struct C : Count<C>, Count<A> { int c; };
struct Arg { Arg(int k = 7) { printf("Arg %d ", k); } Arg(const char *s) { printf("Arg %s ", s); } };
struct D : M, Arg { D() : Arg("x") {} D(int) {} };
struct Agg : M, Count<Agg> { int z; };
struct E1 { E1() { printf("E1 "); } ~E1() { printf("~E1 "); } }; struct E2 { E2() { printf("E2 "); throw 3; } ~E2() { printf("~E2 "); } };
struct F : M, E1, E2 { int f; F() : f(1) { printf("F "); } ~F() { printf("~F "); } };
template <class T, class... Bs> struct Mix : T, Bs... { int k = 0; };
struct Dv : virtual M, Count<Dv> { int d = 4; virtual ~Dv() {} };
struct Self { const void *me; }; struct Em { int id() const { return 5; } }; struct Two : Em, M { }; struct Three : M, Em { };
struct NC { NC() = default; NC(const NC &) = delete; }; struct HasNC : M, NC { int h; };
int main() {
  { A a, b; printf("%d %d %d ", Count<A>::n, a.m, a.a); A c = a; printf("%d ", Count<A>::n); c = b; printf("%d ", Count<A>::n); } printf("%d\n", Count<A>::n);
  Count<A>::n = 0; { A *p = new A[3]; printf("%d ", Count<A>::n); delete[] p; } printf("%d\n", Count<A>::n);
  { B b(5); printf("%d %d %d ", Count<B>::n, b.m, b.b); } printf("%d\n", Count<B>::n);
  { C c; printf("%d %d ", Count<C>::n, Count<A>::n); } printf("%d %d\n", Count<C>::n, Count<A>::n);
  { D d; D e(1); D g(8.5f > 0); } printf("\n");
  { Agg g{{3}, {}, 4}; printf("%d %d %d ", g.m, g.z, Count<Agg>::n); Agg h{}; printf("%d ", Count<Agg>::n); } printf("%d\n", Count<Agg>::n);
  try { F f; } catch (int k) { printf("caught %d\n", k); }
  { Mix<M, Count<int>, Count<long>> x; printf("%d %d %d ", Count<int>::n, Count<long>::n, x.m); } printf("%d %d\n", Count<int>::n, Count<long>::n);
  { Dv *p = new Dv; printf("%d %d ", Count<Dv>::n, p->m); delete p; } printf("%d\n", Count<Dv>::n);
  Two t; Three u; printf("%d %d %d %d\n", t.id(), u.id(), t.m, u.m); HasNC n; printf("%d\n", n.m); struct L : M, Count<char> {}; { L l; printf("%d ", Count<char>::n); } printf("%d\n", Count<char>::n);
  auto lam = [c = A()] { return c.a; }; printf("%d %d\n", lam(), Count<A>::n);
}
