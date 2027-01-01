struct S { int *p; S(int); S(const S &); ~S(); }; struct N { operator S() const; int a; ~N(); }; struct Q : S { Q(); };
int h(const S &r, S v, N n, Q q) {
  if (v) {}
  !v;
  while (r) {}
  v ? 1 : 2;
  for (; q;) {}
  do {} while (v);
  bool b = v;
  bool c(q);
  if (S z = v) {}
  return 0; }
