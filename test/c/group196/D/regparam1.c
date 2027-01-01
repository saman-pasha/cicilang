// the address of a register parameter, and each statement's of a function
int f(void) { register int a = 1; int *p = &a; return *p; }
int g(void) { register int a[3] = { 1 }; int *q = a; return a[0] + q[0]; }
int h(register int a) { int b = sizeof(a); __typeof__(a) c = a; int *e = &a; return *e; }
struct s { int x; int y[2]; };
int k(void) { register struct s v = { 1 }; int *p = &v.x; return v.x + v.y[1] + *p; }
int m(void) { register int (*fp)(void) = k; register int *p = 0; return fp() + (&p[1] == p) + *(&*p); }
int n(void) { register int a[3]; a[1] = 2; return *a + sizeof a; }
