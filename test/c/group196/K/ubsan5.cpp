// ... in C++: a member function, a reference, an enumeration's and a bool's value, a template, a closure (1.6.214)
#include <cstdio>
#include <climits>
struct P { int a = INT_MAX; int b[2] = {}; int in(int k) { return b[k]; } int get() const { return a; } virtual int v() { return b[0]; } virtual ~P() {} };
struct Q : P { int v() override { return a + 1; } };
enum E { E0, E1, E2, E3 }; enum class F { A, B }; enum G : char { G1 };
int mr(int x) { if (x > 0) return 1; }
int f(int a, int b) { return a + b; }
int ref(int &r) { return r; }
int m(P *p) { return p->get(); }
int vc(P *p) { return p->v(); }
template <class T> T add(T a, T b) { return a + b; }
int sh(int a, int b) { return a << b; }
E le(E *e) { return *e; }
bool lb(bool *b) { return *b; }
F lf(F *f) { return *f; }
int main(int c, char **) {
  std::printf("%d\n", f(INT_MAX, c)); std::printf("%d\n", add(INT_MAX, c)); std::printf("%lld\n", add<long long>(LLONG_MAX, c));
  sh(-1, 2); sh(1, 31); sh(1, 32); sh(3, 31);
  int bad = 7; le((E *)&bad); lf((F *)&bad); lb((bool *)&bad); bad = 3; le((E *)&bad);
  auto l = [&](int x) { return x * INT_MAX; }; std::printf("%d\n", l(2));
  int arr[3] = {1, 2, 3}; int i = c + 2; std::printf("%d\n", (int)(sizeof arr) + (arr[i] == 9));
  int (*fp)(int, int) = f; fp(INT_MIN, -1); P p; m(&p); p.in(2); vc(&p); ref(p.a); if (c > 1) mr(-1);
  return 0; }
