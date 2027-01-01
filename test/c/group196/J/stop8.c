/* 1.6.214: an enumerator's, a bound's, a bit-field's, a subscript's and a list's value of nothing, declarations of nothing, C++'s linkage in C */
enum E { a1 = , c1 };
int h1(void) { return c1 + z1; }
struct S { int a, ;
  int b;
  int c:;
  int d[;
  int e; };
int h2(struct S *s) { return s->e + z2; }
static;
extern;
const;
int h3(int *p) {
  p[;
  register;
  int q[;
  return z3; }
int a2-b2;
int h4(int a) {
  do a--; while a;
  return z4; }
extern "C" int b4;
int h5(void) { return z5; }
