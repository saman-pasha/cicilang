struct inc e2(void) { return 0; }
int e3(void) { return e2(); }
struct inc b2(void);
int b3(void) { return b2(); }
struct inc b4(void) { return b2(); }
struct inc b5(int a) { if (a) return a; }
struct inc b6(struct inc *p) { return *p; }
struct inc b7(double d) { return d; }
struct inc b8(char *s) { return s; }
struct inc b9(void) { return; }
struct inc b10(void) { }
struct inc b11(void) { return nosuch; }
int e5(const struct inc2 *c, struct inc2 *d) { return c->x + d->y + (*c).z; }
