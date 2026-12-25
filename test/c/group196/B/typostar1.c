// a pointer declared by a type's name that is nearly spelled (1.6.214)
typedef struct { int a; } person; int xyz;
int f1(void) { persn *p; person q; p = &q; p->b = 1; return p->a; }
int f2(void) { persn **p; *p = 0; return (**p).a; }
int f3(void) { Unknwn *p; p->a = 1; return 0; }
int f4(int k) { int prson = 2; persno *j; j->a = 1; return prson; }
int f5(int k) { xzy * k; return xyz * k; }
int m2(void) { persn *p; p->a = 1; return 0; }
int m3(void) { persn *p; person q; return q.a; }
int m4(void) { persn *p = 0, *q; return q->a; }
