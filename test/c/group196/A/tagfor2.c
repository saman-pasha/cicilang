/* a tag's scope: a for's and an if's header, a function's parameters and its body (C17 6.2.1/4) */
struct F;
int a1(void) {
  struct F *p;
  return sizeof(struct F);
}
int a2(struct G *p) {
  return sizeof(struct G);
}
int a3(void) {
  for (struct H *p = 0; p;) {
    struct H v; }
  return 0;
}
int a4(void) {
  while (sizeof(struct I *))
    return sizeof(struct I);
  return 0;
}
int a5(void) {
  for (struct s { int a; } x = { 1 }; x.a < 3; x.a++) { struct s y = x; y.a++; }
  struct s z;
  return 0;
}
int a6(int n) {
  while (n--) { struct t { int a; } z; }
  return _Alignof(struct t);
}
int a7(int k) {
  if (k) k = sizeof(struct J *); else
    k = 1;
  struct J v;
  return 0;
}
