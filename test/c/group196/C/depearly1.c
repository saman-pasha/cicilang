struct later;
void t1(struct later *p);
struct later *g0;
int f1(struct later *q) { struct later *r = q; return r == q; }
struct __attribute__((deprecated)) later { int a; };
void t2(struct later *p);
struct later g1;
int f2(struct later *q) { struct later *r = q; return r == q; }
