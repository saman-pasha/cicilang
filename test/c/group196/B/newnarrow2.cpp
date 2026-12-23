// ... and the forms that narrow not (1.6.196)
#include <string>
#include <vector>
struct P { int a; signed char b; };
struct Q { signed char a; Q(signed char x) : a(x) {} };
struct N { P p; float f; };
template <class T> T *mk(int n) { return new T{ (signed char)n }; }
int nx() {
  const int k = 5; constexpr double d = 2.0;
  P *a = new P{ k, 'c' }; P *b = new P{ 1 }; P *c = new P{};
  N *n = new N{ { 1, 2 }, 1.5f }; N *m = new N{ 1, 2, 3 };
  int *i = new int[3]{ 1, 'a', k }; double *e = new double[2]{ 1, 2.5f };
  P *q = new P[2]{ { 1, 2 }, { k, 4 } }; float *g = new float[2]{ d, 16777216 };
  int (*r)[2] = new int[2][2]{ { 1, 2 }, { 3, 4 } };
  Q *s = new Q{ 7 }; int *t = mk<int>(3);
  int x = a->a + b->b + c->a + n->p.b + m->p.a + i[1] + (int)e[1] + q[1].b + (int)g[1] + r[1][1] + s->a + *t;
  delete a; delete b; delete c; delete n; delete m; delete[] i; delete[] e; delete[] q; delete[] g; delete[] r; delete s; delete t;
  return x;
}
struct Q2 { signed char a; float f; Q2(signed char x, float y = 1) : a(x), f(y) {} Q2(const char *) : a(1), f(2) {} };
struct W { int n; template <class T> W(T t, int m) : n(m) {} };
Q2 g{4};
int nz() {
  const int k = 5; std::string s{"abc"}; std::vector<int> v{1, 2}; std::string t{s, 1};
  Q2 q{3}; Q2 r{k, 2}; Q2 *p = new Q2{ 'c', 1.5f }; Q2 z{"x"}; Q2 y = {7, 8}; W w{1.5, 3}; Q2 c{q};
  std::vector<int> vv{v.begin(), v.end()}; std::vector<double> *pd = new std::vector<double>{1, 2};
  int res = q.a + r.a + p->a + z.a + y.a + w.n + c.a + (int)vv.size() + (int)pd->size() + (int)t.size();
  delete p; delete pd; return res;
}
constexpr double gd = 2.0; const double gc = 2.5; constexpr int gi = 7;
struct S3 { static constexpr double sd = 1.5; };
float n2() {
  constexpr double d = 2.0; const double e = 2.5; const int i = 3;
  float a{d}; float b{gd}; float c{S3::sd}; float a2{d + 1}; float a3{gi}; float a4{i}; float a5{-d};
  return a + b + c + a2 + a3 + a4 + a5;
}
#include <cstdio>
int main() { std::printf("%d %d %g\n", nx(), nz(), n2()); return 0; }
