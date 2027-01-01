int f(void);
enum { A = 1, B = f() };
int g(void) { return zz; }
enum { P = f(), Q = 5, S = sizeof(int[(1, 2)]) };
int h(void) { return yy; }
enum { R = 7 / 0 };
int main(void) { return 0; }
