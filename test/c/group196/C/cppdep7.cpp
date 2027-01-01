struct S { [[deprecated("m")]] int m; int k; [[deprecated]] int *q = nullptr; };
struct D : S { int z() { return m; } int y() const { return this->m + k; } };
struct C { [[deprecated("c")]] int m; C(int a) : m(a) {} C() : m() {} int g() { return m; } [[deprecated]] int h() { return m; } };
struct P { S s; };
S g1{1, 2}; S g2 = {3};
int f(S &r, P *p, const S *c) {
  S a = {1, 2}; S b{3, 4}; S d; P e{{1, 2}};
  a.m = 3; r.m++; p->s.m += 2; int *x = &a.m; auto l = [&]() { return a.m; };
  C cc(1);
  return c->m + *x + l() + cc.m + (d.q == nullptr) + e.s.m;
}
