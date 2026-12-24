struct S { int a; };
int g0(void);
void take(struct S s);
void f(struct S s) { s = g0; s = &g0; }
void h(void) { struct S t = g0; (void)t; }
void i(void) { take(g0); }
struct S j(void) { return g0; }
double k(void) { return g0; }
void l(double d) { d = g0; double e = g0; l(g0); }
