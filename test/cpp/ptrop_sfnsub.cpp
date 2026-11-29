struct A { int a; }; struct B { int b; }; struct D : A { int d; };
int main() {
  int x = 1; long y = 2; int *p = &x, *q = &x; const int *cp = &x; long *lp = &y; void *vp = &x; A a; B b; D d; A *pa = &a; B *pb = &b; D *pd = &d; int **pp = &p; const int **cpp = 0;
  int (*g)() = 0; return (g - 1) != 0;
  return 0;
}
