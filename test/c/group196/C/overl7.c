#define O __attribute__((overloadable))
int O f(int *p) { return 1; }
int O f(char *p, int n) { return 2; }
int O g(double d) { return 4; }
int O g(int *q);
int g2(int *r);
int main(void) { long l = 0; long *p = &l; return f(p) + g(p) + g2(p); }
