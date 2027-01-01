extern "C" int printf(const char *, ...);
struct A { int a; }; struct B { int a; B(int x) : a(x) {} int inc() { return ++a; } }; struct C { A x; int n; int all() const { return x.a + n; } };
A ga{3}; A mk() { return ga; } A &rf() { return ga; } int sum(A x, A y) { return x.a + y.a; }
template <class T> T cp(const T &t) { return T(t); } template <class T> int via(T &&t) { t.a = 90; return t.a; }
int main() { A a{1}; const A ca{2}; A v[2] = {{4}, {5}}; A *p = &a; C c{{6}, 7}; B b(8);
  printf("%d %d %d %d\n", A(a).a, A(ca).a, A(v[1]).a, A(*p).a); printf("%d %d %d\n", A(mk()).a, A(rf()).a, A(c.x).a); printf("%d %d\n", sum(A(a), (A)ca), sum(A(v[0]), static_cast<A>(*p)));
  A x = A(a), y(A(ca)), z{A(v[0])}; A w = A(A(a)); x.a = 50; printf("%d %d %d %d %d\n", a.a, x.a, y.a, z.a, w.a); via(A(a)); via((A)a); printf("%d\n", a.a); via(a); printf("%d\n", a.a); a = A(ca); printf("%d\n", a.a);
  printf("%d %d %d\n", C(c).all(), ((C)c).x.a, C(c).n); printf("%d %d %d\n", B(b).inc(), ((B)b).inc(), b.a); A *q = new A(A(ca)); printf("%d\n", q->a); delete q; auto r = A(v[1]); r.a++; printf("%d %d\n", r.a, v[1].a); printf("%d %d\n", cp(c).n, cp(b).a); A t = true ? A(a) : A(ca); printf("%d %zu\n", t.a, sizeof(A(a))); const A &cr = A(v[0]); v[0].a = 0; printf("%d\n", cr.a); (void)A(a); decltype(A(a)) dd = a; printf("%d\n", dd.a); auto l = [k = A(a)] { return k.a; }; a.a = 77; printf("%d\n", l()); C cc{A(a), 3}; printf("%d\n", cc.x.a); A arr[] = {A(a), A(ca)}; printf("%d %d\n", arr[0].a, arr[1].a); }
