// a record of no name in the words, by its key's place and the scopes that hold it (1.6.218)
struct { int j; void f(); } gw;
int g1() { return gw.k; }
struct s { struct { int a; } in; union { int b; } un[2]; };
int g2(s v) { int *p = v.in; return v.in.b + v.un[0].c; }
int g3() {
  struct { int q; } z;
  int *p = z;
  auto y = z;
  return y.r;
}
namespace n { struct { int nq; } z; union { int j; } w; }
int g4() { return n::z.r; }
int g5() { union { int j; } w, x; w.k = 1; return x; }
typedef struct { int tq; } T;
int g6(const T t) { int *p = t; return t; }
struct r { struct { union { int x; } u; } in; } rr;
int g7() { return rr.in.u.b; }
struct o { int f() { struct { int oq; } z; return z.k; } };
