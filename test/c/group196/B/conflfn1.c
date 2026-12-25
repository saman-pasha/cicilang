// a function defined again with another type: no redefinition, its first type for the calls (1.6.214)
int p(int);
int p(char *);
int q(int);
double q(int a) { return a; }
extern int r(int, int);
static int s(int x) { return x; }
int r(int a) { return a; }
void t(void) { p("a"); p(1); double d = q(1) % 2; r(1); r(1, 2); s(1); }
int s(int x, int y) { return x + y + s(1) + s(1, 2); }
int m1(int a) { return a; }
int m1(void) { return 1; }
int m2(void) { return m1(3) + m1(); }
struct a { int x; } o1(void); struct b { int y; };
struct b o1(void) { struct b v = { o1().x }; return v; }
int o2(void) { return o1().x; }
int u1(void) { int u2(int); return u2(1); }
int u2(char *s) { return *s; }
int u3(void) { return u2("a") + u4(3); }
double u4(int a) { return a; }
