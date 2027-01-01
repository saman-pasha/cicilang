// commas whose left operand has no effect in C++'s constants (1.6.184)
int a1[(1, 2)];
int g = (3, 4);
void f() { static int s[(5, 6)]; int x = (7, 8); (void)x; (void)s; }
enum { E1 = (1, 2) };
static_assert((1, 1), "x");
struct S { int m[(1, 3)]; int w : (1, 3); };
int k = (1 == 1, 2);
int r(int x) {
  int v[(1, 2)];
  switch (x) { case (1, 2): return 1; }
  v[0] = 0;
  return alignof(int[(1, 2)]) + sizeof(int[(3, 4)]) + v[0];
}
alignas((1, 8)) int al;
int __attribute__((aligned((1, 8)))) al2;
int *cl = (int[(1, 2)]){1, 2};
enum { E3 = (1, 2, 3) };
[[gnu::aligned((1, 8))]] int al3;
int main() { return 0; }
