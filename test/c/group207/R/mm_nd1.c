int f(void) {
  int *q = 0; int v = *(int *)0; *(int *)0 = 1; v += *(volatile int *)0; v += *q; v += ((int *)0)[0]; v += *(char *)(void *)0;
  return v; }
int g(void) {
  int v = 0;
  v += *(char *)(void *)0;
  v += ((int *)0)[0];
  v += *(int *)0;
  *(int *)0 = 1;
  return v; }
