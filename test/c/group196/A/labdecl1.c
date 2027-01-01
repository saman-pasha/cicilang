/* a declaration after a label, C23's */
int f(int a) {
 L: int zz = a;
  if (a) goto L;
  switch (a) {
  case 1: int b = 3; return b;
  case 2: case 3: M:
    typedef int T;
    T t = 4; return t;
  default: ; int c = 3; return c;
  }
  if (a) goto M;
 N: _Static_assert(1, "a");
  if (a) goto N;
 O: a++;
  if (a) goto O;
  return zz;
}
