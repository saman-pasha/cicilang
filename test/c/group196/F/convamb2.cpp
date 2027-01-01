struct Two { operator int(); operator long(); }; struct One { operator int(); operator double(); }; double g(double x); struct K { K(double); void m(int, double z); };
void f0(Two t) { switch (t) { } g(t); K k(t); k.m(1, t); }
void f1(One o) { switch (o) { case 1: ; } }
template <class T> T id(T t) { return t; } void f2(Two t) { id<double>(t); double a[2] = {t, 1}; K *k = new K(t); }
struct C { operator int(); operator double(); };
void h0(C &b) { !b; }
void h1(C &b) { b ? 1 : 2; b && b; while (b) { } }
