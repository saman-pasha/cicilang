_Atomic int a; int i; _Atomic long l; _Atomic(int *) ap;
int *q1 = &a;
_Atomic int *q2 = &i;
int f1(int *p); int f2(_Atomic int *p);
int g(void) { f1(&a); f2(&i); int *x = &a; x = q2; q2 = x; return x == q2; }
void *v1 = &a; const _Atomic int *q3 = &a; _Atomic int *q4 = &l;
int *r(void) { return ap; }
int *r2(void) { return &a; }
long *r3 = (long *)&l;
