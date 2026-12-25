struct S { int v; int f(int k) { return v + k; } int h(int &k) { return k++; } };
template <class C, class R, class... As> R call(C &c, R (C::*f)(As...), As... as) { return (c.*f)(as...); }
int main() { S s{3}; int o = 1; int r = call(s, &S::f, 4);
  r += call(s, &S::h, o);
  r += call(s, &S::f, 'c');
  return r; }
