// constructors that a class inherits, and its own of the same parameters, which hide them (1.6.196)
extern "C" int printf(const char *, ...);
typedef int num; struct P { int v; };
struct S { S() : a(5) {} S(int x) : a(x) {} explicit S(const char *s, int n = 2) : a(s[0] + n) {} S(P *p) : a(p->v) {} S(double, double) : a(99) {} int a; };
struct R : S { R() : S(1) {} using S::S; };
struct R2 : S { using S::S; int b = 2; };
struct R3 : S { using S::S; R3(num x) : S(x + 100) {} R3(P *p) : S(p->v * 2) {} };
struct D0 { D0(int x = 3) : a(x) {} int a; }; struct D1 : D0 { using D0::D0; int c = 7; };
template <class T> struct TB { T t; TB() : t(T(6)) {} TB(T x) : t(x) {} }; template <class T> struct TD : TB<T> { using TB<T>::TB; TD(T a, T b) : TB<T>(a + b) {} };
int main() {
    P p{8}; R q, r(7), r1("A"); R2 s, t(9), t2(&p); R3 u(1), u2(&p), u3("A", 0), u4(1.0, 2.0); D1 d, d2(4); TD<int> w, x(5), y(5, 6);
    printf("%d %d %d\n", q.a, r.a, r1.a); printf("%d %d %d %d %d\n", s.a, s.b, t.a, t.b, t2.a); printf("%d %d %d %d\n", u.a, u2.a, u3.a, u4.a); printf("%d %d %d %d %d\n", d.a, d.c, d2.a, d2.c, (int)sizeof(d)); printf("%d %d %d\n", w.t, x.t, y.t);
}
