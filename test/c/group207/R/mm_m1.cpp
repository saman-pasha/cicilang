struct A { int a = 1; }; struct B { int b = 2; int *o; }; struct D : A, B { int d = 4; };
static D gd;
B *v4 = reinterpret_cast<B *>(&gd);
int f(D *p) { B *q = reinterpret_cast<B *>(p); static B *s = reinterpret_cast<B *>(&gd); return q->b + s->b; }
