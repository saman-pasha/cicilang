struct I; struct F { int x; }; struct G { struct F f; struct I *p; struct I &r; struct G2 *q; }; struct Q1 { struct I i; }; class Q2 { public: Q2(); struct I i[2]; };
int f() { struct F y; struct L { struct I i; int k; }; struct { struct I j; } u; return 0; }
struct F2 { struct N { int k; }; struct N n; struct M; struct M *m; struct M { int z; }; struct M mm; };
