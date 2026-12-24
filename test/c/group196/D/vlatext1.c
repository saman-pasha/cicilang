int f(void); struct S { int m; int *q; };
void g(int n, int m, struct S *s, int *a) {
  int (*p1)[n]; int (*p2)[n + 1]; int (*p3)[n * (m + 2)]; int (*p4)[(n * m) + 2]; int (*p5)[s->m]; int (*p6)[a[0]]; int (*p7)[f()]; int (*p8)[n++]; int (*p9)[-n]; int (*pa)[*a]; int (*pb)[n - (m - 1)]; int (*pc)[n << 2]; int (*pd)[n][3][m];
  int (*pe)[(*s).m]; int (*pf)[++n]; int (*pg)[s->q[2] % 7];
  char *c; c = p1; c = p2; c = p3; c = p4; c = p5; c = p6; c = p7; c = p8; c = p9; c = pa; c = pb; c = pc; c = pd; c = pe; c = pf; c = pg; }
int main(void) { return 0; }
