// clang's note of each error in a function (1.6.196)
int g1(int a);
int g2(int *a);
struct S { const int m; };
struct U;
int h1(void) { return g1(1, 2); }
int h2(void) { return g1(); }
int h3(void) { struct S s = { 1 }; return g2(s); }
int h4(void) { return g2(3); }
int h5(void) { struct U s; return 0; }
int h6(int a) {
  switch (a) {
  case 1: return 1;
  case 1: return 2;
  }
  switch (a) {
  default: return 1;
  default: return 2;
  }
  return 0;
}
void h7(void) {
x: ;
x: ;
}
int h8(void) {
  const int a = 1;
  struct S s = { 1 };
  a = 2;
  s.m = 2;
  return 0;
}
int h9(int c) {
  goto y;
  int a[c];
y:
  return 0;
}
int h10(int a, int a) { return 0; }
int h11(void) {
  int b;
  int b;
  return 0;
}
int h12(struct U *p) { return p->a; }
int main(void) { return 0; }
