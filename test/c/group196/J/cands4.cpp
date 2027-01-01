// the notes of an argument of class type, of an argument that a `&' or a `*' would mend, which stand first, and of each form of a construction
class S { public: S(int); int a; }; struct T { int b; T(int); }; struct P { int c; };
void f(S); void f(S &, int);
struct K { K(S); K(T *); K(S *); };
struct V { V(P); };
struct W { void m(P) {} void m(T *) {} void m(P *) {} };
void g(P *); void g(double *); void g(T *); void g(int, int);
int main() {
  T t(1);
  f(t); f(t, 1); f("a"); g(t);
  K k(t);
  K *p = new K(t);
  K q = K(t);
  V v(t);
  W w; w.m(t); w.m(1);
  return 0;
}
