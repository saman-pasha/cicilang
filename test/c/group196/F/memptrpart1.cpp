// the operands of a refused expression: a pointer to member is right (1.6.214)
struct S { int k; int m(int); static int s(int); }; int g(int S::*); int h(char *); int i(int (S::*)(int)); int j(int (*)(int));
int a() { return g(&S::k) + h(1.5); }
int b() { return i(&S::m) + h(1.5); }
int c() { return j(&S::s) + j(S::s) + h(1.5); }
int d() { int S::*p = &S::k; return (h(1.5), g(&S::k)); }
int e(S &s) { return s.*(&S::k) + h(1.5) + (s.*&S::m)(1); }
