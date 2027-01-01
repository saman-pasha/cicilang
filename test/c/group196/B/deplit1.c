struct S { int a; int m __attribute__((deprecated)); };
int g(struct S *p);
struct S *gp = &(struct S){ 1,
  2 };
int f(void) { return g(&(struct S){ 1, 2 }) + g(&(struct S){ 1,
  3 }) + (struct S){ 4, 5 }.a; }
struct S9 { int a; int m __attribute__((deprecated)); };
int f9(void) {
  struct S9 *p = &(struct S9){
    1,
    2
  };
  return p->a + ((struct S9){
    1, 2 }).a;
}
