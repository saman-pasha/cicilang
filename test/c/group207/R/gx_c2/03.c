typedef struct S { int a; } T
T y(T);
int g(T *p) { return p->a + (*p).a; }
int h(T q) { return q.a; }
