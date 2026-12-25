// a member whose bound names what nothing declares: the class stands (1.6.214)
struct S { int a[undecl(3)]; int b; };
struct U { int a[nosuch]; int b; };
int f() { S p; p.b = 1; return p.x + zz; }
int h() { U p; p.b = 1; return p.x + zz; }
