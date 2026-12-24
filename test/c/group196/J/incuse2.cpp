// a member, a step, a subscript and a call's result of a class declared alone (1.6.214)
struct I;
int f2(I *p) { p->x = 1; return 0; }
int f3(I &p) { p.x = 1; return 0; }
int f4(I &p) { return p.m(); }
int f5(I *p) { return p->m(); }
int f6(I *p) { p++; return 0; }
int f7(I *p) { return p[1].x; }
struct E { };
int f9(E *p) { return p->x; }
E er();
int h1() { return er().x; }
I ri();
int h2() { ri(); return 0; }
int h3() { return ri().x; }
int h4() { return sizeof(ri()); }
void h5() { I &r = ri(); }
I *mk();
void d1() { I *p = mk(); delete p; }
