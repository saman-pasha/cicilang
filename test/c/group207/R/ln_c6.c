struct S { int k; int *q; };
int *f2(struct S *p, int i, struct S s) {
  struct S j = { 1,
     s };
  struct S m = { .k = 1,
     .q = s };
  int a[2] = { 1,
     s };
  int b[2] = { 1,
     p };
  s = (struct S){ 1,
     s };
  return 0;
}
