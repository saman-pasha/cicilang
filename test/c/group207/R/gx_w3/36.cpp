namespace n { struct B { struct C *c;
 int f() { return c->x; } };
int g(struct C *p) {
 return p->x; }
int h(B &b) { return
 b.c->x; }
struct C { int x; }; }
