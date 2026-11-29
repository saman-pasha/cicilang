int main() { int x = 1; int *p = &x; int **pp = &p;
  const long *const *q = pp; return q != 0; }
