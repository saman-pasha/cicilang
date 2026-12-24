// a member's declarator of no name
struct S { int a; int *; int c; };
struct T { int a; int (*); int d; };
struct T1 { int a; int **, d; };
union U { const int *; float f; int :3; struct { int x; }; int g[2]; };
struct V { int [3]; int n; }; int f(struct T *t, struct V *v) { return t->d + v->n; }
int g(void) { struct L { char *; int k; } l = { 1 }; return l.k; }
