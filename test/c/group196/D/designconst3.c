// a case's call and a range designator that are no constants (1.6.196)
int g(int);
int f(int x) {
  switch (x) { case g(1): return 1; }
  return 0;
}
int n;
int a[5] = { [1 ... n] = 1 };
