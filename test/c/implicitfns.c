/* calls of functions that nothing declares, below C23: the error once in each function that calls, and the words of the
   function after it and of the later functions, as clang says them (1.6.173), for the driver gate */
int g(int a) { if (a) return 1; }
int k(void) { int r = undeclared_fn(1, 2.0); r += undeclared_fn(3); return r; }
int m(int a) { undeclared_fn(); int b[2]; if (0) b[3] = 1; if (a) return 1; }
int n(void) { return other_fn("x") + 1.5; }
int a1(int x) { int b[2]; if (0) b[3] = 1; if (x) return 1; }
int main2(int argc, char **argv) {
  int a[3];
  if (0) a[5] = 1;
  other_fn2(argc);
  if (0) a[6] = 1;
  return 0;
}
int z1(int x) { int c[2]; if (0) c[4] = 1; if (x) return 1; }
