// a member that an unnamed record of a record has not, by its holders' names (1.6.214)
struct A { int k; struct { int x; } in; union { int u; float f; } un; struct { char m; struct { int d; } deep; } mid; };
typedef struct { struct { char xb; } in; } B;
typedef struct T { int k; struct { long xt; } in; } T;
union U { struct { short xu; } in; int k; };
struct { struct { double xg; } in; } g;
int f(struct A *a, B *b, T *t, union U *u) {
  a->in.z = 1;
  a->un.z = 1; a->mid.z = 1; a->mid.deep.z = 1;
  b->in.z = 1; t->in.z = 1; u->in.z = 1; g.in.z = 1;
  return 0;
}
int h(void) { struct L { struct { int xl; } in; } l; l.in.xl = 1; return l.in.xl; }
