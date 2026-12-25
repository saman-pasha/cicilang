struct S { int a; S *n; int m(int); };
S *mk(int);
S g3 = { mk(1)->zz };
S g4 = { mk(1)->a, mk(2)->b };
int g5 = mk(1)->zz;
S *g6 = mk(2)->yy;
struct K { int a; K(int); }; K k1(mk(1)->zz); K k2 = mk(1)->n->q;
