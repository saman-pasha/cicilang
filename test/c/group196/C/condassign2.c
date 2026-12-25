/* 1.6.214: ... and C's does not */
int f(int *up, int x) { return x == 0 ? 0 : up[x] = x + 1; }
int g(int c, int a, int b) { return c ? a : (b = 2); }
