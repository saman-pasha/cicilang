int h6(int a) {
  int *p = &3;
  int *q = &(a + 1);
  int *r = &a++;
  return *a; }
int h7(int a) { int *p = &3; int b = *a; return 0; }
int h8(int a) { a + 1 = 2; a - 1 = 3; return 0; }
int h9(int a) { return *a + *a; }
int i1(int a) { int *p = &3; int *q = &4; return x + x; }
int i2(int a) { int x = "a"; int y = "b"; return 0; }
int i3(int a) { f(1); g(2); return 0; }
int i4(int a) { a.x = 1; a.y = 2; a.x = 3; return 0; }
long i5(int *a, int *b) { void *v = a; return a - b + *v; }
long i6(int *a) { return sizeof a + *a.x; }
_Bool i7(int *a) { return (a - a) == "x" ; }
_Bool i8(int *a) { return sizeof(a) == "x" ; }
int j1(int a, int a) { return a; }
int j2(int a) { l: a++; l: a++;
  l: a++; return a; }
