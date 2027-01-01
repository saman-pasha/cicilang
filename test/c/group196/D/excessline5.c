struct S { int a; int b; }; int k;
void h(struct S *);
void g(void) {
  h((struct S[2]){
    { k, k,
      k },
    { k, k,
      k } });
  static int *t[2] = { 0, 0,
    0 };
  (void)t;
}
