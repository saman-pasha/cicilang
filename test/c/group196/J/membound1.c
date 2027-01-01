/* a member whose bound is refused: the record stands (1.6.214) */
int g(void);
struct T { int m[g()]; int k; };
struct S { int a[undecl(3)]; int b; };
struct U { int a[nosuch]; int b; };
int f(void) { struct S p; p.b = 1; return p.x + zz; }
int h(void) { struct U p; p.b = 1; return p.x + zz; }
int i(void) { struct T p; p.k = 1; return p.x + zz; }
