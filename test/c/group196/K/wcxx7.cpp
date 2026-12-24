int g(); struct S { operator bool() const; ~S(); };
int f(int p1) {
  if (int k = p1) { }
  if (int k2 = p1) { return k2; }
  while (int w = g()) { }
  for (; int x = g(); ) { }
  switch (int s = g()) { default: break; }
  if (int q = g(); q > 1) { }
  if (int q3 = g(); p1 > 1) { }
  if (S z = S()) { }
  if (int n = g()) return 1; else if (int m = g()) return 2;
  if (int *ptr = &p1) { }
  return 0; }
