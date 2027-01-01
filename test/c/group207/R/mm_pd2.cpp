struct A; void f(int (*p)(A *), int k, int (*q)(int)) { p(k);
  p(3);
  q(&k);
  p(false);
  p(1L); p(0L); q(__null); p('\0'); }
