struct s1 { int a; 3 int b; };
struct s2 { int a; ) int b; int c; };
struct s3 { int a; else int b; };
struct s4 { ~ int a; int b; };
struct s5 { int a; x int b; };
struct s6 { x; int y[3]; };
struct s7 { int x; y[3]; int z; };
struct s8 { int x int y[3]; };
struct s9 { int y 3 ] ; int z; };
enum e1 { , B = 2 };
enum e2 { A2 , = 2 };
enum e3 { = 1, B3 };
int f(struct s6 *p, struct s7 *q, struct s8 *r, struct s9 *t) { return p->x + q->y + q->z + r->x + t->y + t->z + B + A2 + B3 + undecl; }
struct p { int x; };
int h(struct p *q) { q->x = 1; return q->x;
int zz(void) { return undecl; }
