// writes through a const array typedef, clang++'s words
typedef int A3[3];
const A3 ca = {1, 2, 3};
struct S { const A3 m; A3 n; };
void f(S &s, const S &c) {
  ca[0] = 1;
  int *p = ca;
  const A3 &r = ca;
  r[1] = 2;
  int &q = r[0];
  s.m[0] = 3;
  s.n[0] = 4;
  c.n[1] = 5;
}
