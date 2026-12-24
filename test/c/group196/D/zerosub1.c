struct E {}; struct F { int a[0]; }; typedef struct E ET; union U {};
long d1(struct E *p, struct E *q) { return p - q; }
long d2(struct F *p, struct F *q) { return p - q; }
long d3(int (*p)[0], int (*q)[0]) { return p - q; }
long d4(const ET *p, ET *q) { return p - q; }
long d5(ET *p, const ET *q) { return p - q; }
long d6(void *p, void *q) { return p - q; }
long d7(int n, int (*p)[n], int (*q)[n]) { return p - q; }
long d8(int n, int (*p)[3][n], int (*q)[3][n]) { return p - q; }
long d9(int n, int (**p)[n], int (**q)[n]) { return p - q; }
long d10(union U *p, union U *q) { if (p - q) return 1; return p - q > 0 ? p - q : 0; }
long d11(struct E *p, struct E *q) { p -= 1; return &p[1] - q; }
long d12(const struct E (*p)[4], const struct E (*q)[4]) { return p - q; }
int n = 3; long d13(void) { int a[4][n]; return &a[3] - &a[1]; }
long d14(void) { int a[4][n]; return &a[3] - a; }
int main(void) { return 0; }
