// a case's call of what nothing declares, clang's two errors (1.6.196)
int f(int x) {
  switch (x) { case g(1): return 1; }
  return 0;
}
int n;
int a[5] = { [1 ... n] = 1 };
int b[5] = { [zz ... 3] = 1 };
int main(void) { return 0; }
