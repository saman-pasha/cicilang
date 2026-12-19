int *cl = (int[(1, 2)]){1, 2};
int (*pp)[2] = (int (*)[(3, 2)])0;
int cmain(void) { int *q = (int[(4, 2)]){1, 2}; return q[0] + cl[0] + (pp != 0); }
int f(void) { static int a[(1, 2)]; return a[0]; }
int g(void) { int *q = (int[(4, 2)]){1, 2}; return q[0]; }
int h(int v) { static int b[(5, 2)]; int *r = (int[(6, 2)]){1, 2}; return b[0] + r[0] + v; }
