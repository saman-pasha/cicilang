namespace n { int a; namespace m { int b; } struct S { int k; }; }
int f(int ar, int *p) {
  n::zz(ar);
  n::m::zz(ar);
  n::zz(ar, 1);
  n::zz(ar) + 1;
  n::zz(1);
  n::zz();
  n::zz(p[0]);
  n::zz(*p);
  n::zz(ar)(1);
  n::zz((ar));
  n::zz(ar) = 1;
  n::zz(ar), n::a;
  (void)n::zz(ar);
  n::S::zz(ar);
  int k = n::zz(ar);
  return n::zz(ar);
}
