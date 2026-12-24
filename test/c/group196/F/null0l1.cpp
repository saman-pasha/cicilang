struct S { int *m; };
int *g = (void *)0L;
int f(int *p) { return !p; }
int main() {
  int *p = (void *)0L;
  int *q = __null, *r = (int *)(void *)0L;
  void *v = (void *)0L;
  q = (void *)0L;
  S s = {(void *)0L};
  return f((void *)0L) + !q + !r + !v + !s.m;
}
