int printf(const char *, ...); int puts(const char *);
int f1(int x1) {
  const int c1 = 1;
  int a1 = _Generic(int, int: 1, default: 2);
  int b1 = _Generic(const int, int: 1, const int: 5, default: 2);
  int d1 = _Generic(int[3], int *: 1, int[3]: 3, default: 2);
  int e1 = _Generic(void, int: 1, void: 3);
  int g1 = _Generic(typeof(c1), const int: 7, int: 8);
  int h1 = _Generic(int(int), int(int): 3, default: 9);
  return a1 + b1 + d1 + e1 + g1 + h1;
}
int f2(int x2) {
  int e2 = _Generic(int, long: 1, char: 3);
  return e2;
}
struct i3;
int f3(int x3) {
  int e3 = _Generic(struct i3, long: 1, default: 3);
  return e3;
}
int f4(int x4) {
  int e4 = _Generic(int[x4], long: 1, default: 3);
  return e4;
}
struct s5 { int a5, b5; };
void f5(void) {
  struct s5 x5 = { a5: 1, b5: 2 };
  struct s5 y5 = { c5: 1 };
  int z5[2] = { [0] 1, [1] 2 };
  for (_Static_assert(0, "no"); 0; ) ;
  for (_Static_assert(1, "no"); x5.a5; ) ;
}
struct s6 { int a6; };
int go6(void) {
  struct s6 v6 = { 1 };
  { struct s6; struct s6 *p6 = 0; sizeof(*p6); p6 = &v6; struct s6 w6; p6->a6; struct s6; }
  { enum e6; union s6; union s6 *q6; }
  struct s6;
  struct s6 x6;
  struct s6 *y6 = &v6;
  return 0;
}
void g6(void) { struct n6; struct n6 *p6; struct n6 { int k6; }; p6->k6 = 1; { struct n6 *q6 = p6; q6->k6 = 2; struct n6; q6 = p6; struct n6 *r6 = p6; } }
void g7(void) {
  struct s7;
  struct s7 *p7 = 0;
  int n7 = sizeof(*p7);
  p7->a7;
}
struct s8 { int a8; };
void g8(void) {
  struct s8;
  struct s8 *p8 = 0;
  int n8 = sizeof(*p8);
  p8->a8;
}
struct s9 { int a9; };
void g9(void) {
  { struct s9; }
  { struct s9;
    struct s9 *p9 = 0;
    int n9 = sizeof(*p9); }
}
int x10; int a10[3]; int f10(int); struct s10 { int k10; } st10;
void g10(void) {
  __auto_type *p10 = &x10;
  __auto_type *q10 = a10;
  __auto_type *r10 = f10;
  __auto_type **pp10 = &p10;
  __auto_type *const cp10 = &x10;
  __auto_type const *kp10 = &x10;
  __auto_type *y10 = 5;
  __auto_type *z10 = &st10, w10 = st10;
  __auto_type m10 = 1, *n10 = &m10;
  char *c1_10 = p10;
  char *c2_10 = q10;
  char *c3_10 = r10;
  char *c4_10 = pp10;
  char *c5_10 = cp10;
  char *c6_10 = kp10;
  char *c7_10 = z10;
  char *c8_10 = n10;
  __auto_type u10 = 1, *v10 = &st10;
}
__auto_type *gp10 = &x10;
static __auto_type *sp10 = a10;
int main(void) { return 0; }
