// names in a scope that has them not, `this' in a free function, a range-for over no range, a handler's unknown type, a delete of a function
struct S { int a; void m(int); static int st; static int sf(); };
int g(int);
enum E { A };
enum class F { X };
int f1() { S::nosuch = 1; return 0; }
int f2() { return S::a; }
int f3() { return S::nosuch2(); }
int f4() { return E::B; }
int f5() { return (int)F::Y; }
int f6() { return this->a; }
int f7() { try { } catch (nosuch n) { } return 0; }
int f8() { S s; int *p = 0;
  for (auto x : g) ;
  for (auto x : s) ;
  for (int i : 5) ;
  for (int i : p) ;
  return 0; }
int f9() { delete g; return 0; }
struct D : S { int f() { return S::a + D::a + S::st + S::sf(); } int k = sizeof(S::a); };
int fa() { return S::sf() + S::st + E::A + (int)F::X; }
int (S::*pm) = &S::a;
