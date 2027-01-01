// a class's value that a return, an argument by value or a throw copies, its copy constructor deleted or private (1.6.214)
struct S { S(const S &) = delete; S(); int a; void m(S); };
struct D { D(const D &) = delete; D(); ~D(); };
struct P { private: P(const P &); public: P(); };
struct M { M(M &&) = delete; M(); };
struct T { S s; };
void g(S);
void h(int, S named);
template <class U> U id(U u) { return u; }
S r1() {
  S t;
  return t;
}
S r2(S &s) { return s; }
D r3() {
  D t;
  return t;
}
P r4() {
  P t;
  return t;
}
P r5(P &p) { return p; }
M r6() {
  M m;
  return m;
}
T r7(T &t) { return t; }
void a1(S &s) {
  g(s);
  h(1, s);
  s.m(s);
}
void a2(S &x) {
  id(x);
}
void t1(S &s) { throw s; }
struct Q { ~Q() = delete; };
void d1(Q *q) { delete q; }
void d2() {
  Q q;
}
void d3() { delete[] "a"; }
void d4() {
  switch ("a") {
    case 1: break;
  }
}
void d5() {
  for (nosuch x : 3) { }
}
int main() { return 0; }
