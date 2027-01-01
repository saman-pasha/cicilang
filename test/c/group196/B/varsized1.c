/* a member whose record ends in a flexible array, not the last of its struct, and a flexible array in a union, which clang takes (1.6.214) */
struct FA { int n; int d[]; };
typedef struct FA fa_t;
union UF {
  struct FA f;
  int b;
};
struct S1 {
  struct FA f, g;
  int : 3;
};
struct S2 {
  const fa_t f;
  union UF u;
  int x;
};
struct S4 {
  struct { int n; int d[]; } in;
  int x;
};
struct S5 {
  struct { int q; struct FA h; char c; } in;
  struct S2 s;
  int x;
  struct FA last;
};
struct S6 {
  struct FA *p;
  struct FA a[2];
  struct FA e;
  int d[];
};
typedef struct {
  int n;
  char s[];
} str_t;
struct S7 {
  str_t s;
  char buf[32];
};
int f(void) {
  struct L { str_t s; char buf[32]; } l;
  static struct { struct FA hdr; int data[4]; } st = { { 4 }, { 1, 2, 3, 4 } };
  return st.hdr.n + sizeof l;
}
union U1 { int a; int d[]; int x; };
union U2 { int d[]; };
struct S8 { union { int a; int d[]; int x; } u; int y; };
struct S9 { int n; union { int d[]; char c[]; }; };
int g(void) { return sizeof(union U1) + sizeof(struct S9); }
