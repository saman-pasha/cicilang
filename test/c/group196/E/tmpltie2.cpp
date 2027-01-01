struct A { template <class T> int m(T) { return 1; } template <class T> int m(const T &) { return 2; } template <class T> int o(T, int) { return 1; } template <class T> int o(int, T) { return 2; }
  template <class T> int c(T) { return 1; } template <class T> int c(T) const { return 2; } template <class T, class U> static int s(T, U, int) { return 1; } template <class T, class U> static int s(T, int, U) { return 2; } };
int f() { A a; return a.m(1); }
int g() { A a; return a.o(1, 2); }
int h() { A a; const A b{}; return a.c(1) + b.c(2) + A::s(1, 2, 3); }
struct C { template <class T> C(T, int) {} template <class T> C(int, T) {} };
C c(1, 2);
int cc() { C d(3, 4); return 0; }
struct Q {}; template <class T> int operator%(T, Q) { return 0; } template <class T> int operator%(Q, T) { return 1; }
int op() { return Q() % Q(); }
int main() { return 0; }
