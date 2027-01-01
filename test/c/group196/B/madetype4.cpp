int *d1(int *a, int *b) { int *p = a - b; return p; }
int *d2(int *a, int *b) { int *p = 0; p = a - b; return p; }
int *d3(int *a, int *b) { return a - b; }
int *d4(long a) { int *p = a; p = a; return a; }
int *d5(int *a, int *b) { int *p = a - b + 1; int *q(a - b); int *r{a - b}; return p; }
int *d6() { int *p = sizeof(int); int *q = sizeof p * 2; return q; }
struct T { int *p; T(int *q) : p(q - q) {} };
int *g1 = &g1 - &g1;
void t(int *);
void d7(int *a, int *b) { t(a - b); t(sizeof a); int c = (a - b); int *e = a + (a - b); }
