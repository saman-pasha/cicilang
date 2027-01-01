struct { int a; } x; struct { int a; } y; struct { int a; } z, *pz; typedef struct { int a; } T; T t; T t2;
struct s { struct { int a; } p; struct { int a; } q; } v;
union { int a; } u1, u2; union { int a; } u3;
void f(void) { z = z; pz = &z; t = t2; u1 = u2; v.p = v.p; }
void g(void) { struct { int a; } l1, l2; struct { int a; } l3; l1 = l2; struct { int a; } *p1 = &l1; (void)p1; (void)l3; }
void h(void) { x = y; }
void i(void) { v.p = v.q; }
void j(void) { u1 = u3; }
void k(void) { t = x; }
void l(void) { struct { int a; } l1; struct { int a; } l3; l1 = l3; }
void m(void) { pz = &x; }
int main(void) { return 0; }
