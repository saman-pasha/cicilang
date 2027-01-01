#define FN(name) int name(void) { return 1; }
#define OBJ(n) int n = 3
#define LB(x) x:
#define EN(x) enum { x }
#define TD(t) typedef int t
#define ST(t) struct t { int a; }
FN(a)
FN(a)
OBJ(b);
OBJ(b);
int f(int n) {
  LB(p) n++;
  LB(p) return n;
}
EN(q);
EN(q);
TD(t); 
typedef long t;
ST(s);
ST(s);
int g(int x) { OBJ(x); OBJ(y); OBJ(y); return x; }
#define ENUM(a) enum { a, a }
ENUM(q2);
