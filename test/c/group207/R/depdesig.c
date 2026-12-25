enum { E1, E2 __attribute__((deprecated)) = 2 };
struct P { int a; int b __attribute__((deprecated("use a"))); int c[2]; };
struct O { struct P p; int d __attribute__((deprecated)); };
struct P g = { .b = E2, .a = E2 };
struct O tab[2] = { [1].d = E2, [0] = { .p = { .b = E2 }, .d = 1 } };
int use(struct P *p, int x);
int main(void) {
  struct O o = { .p.b = E2, .d = E2 };
  struct P q = { 1, .b = o.d,
                 .c = { E2 } };
  return use(&(struct P){ .b = E2, .a = q.b }, E2);
}
