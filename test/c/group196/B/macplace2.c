#define ID(x) x
#define SET(a, b) a = b
#define SETQ(a) a = q
#define EQ =
#define WRAP(a) do { SETQ(a); } while (0)
int *q;
int f1(int a) { SET(a, q); return a; }
int f2(int a) { SETQ(a); return a; }
int f3(int a) { a EQ q; return a; }
int f4(int a) { ID(a = q); return a; }
int f5(int a) { WRAP(a); return a; }
int f6(int a) { ID(a) = q; return a; }
int f7(int a) { a = ID(q); return a; }
int f8(int a) { ID(SETQ(a)); return a; }
