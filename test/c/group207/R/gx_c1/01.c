int a[4], b[4];
int d2 = &a[4] == &b[0];
int *p = &a[4];
int *q = &a[5];
int d3 = (&a[4] - &a[0]);
int f(void) { int d = &a[4] == &b[0]; int *r = &a[4]; int *s = &a[5]; int e = &a[4] - a; return d + *r + *s + e + a[4] + (&a[4] != 0); }
