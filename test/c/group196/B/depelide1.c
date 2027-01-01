struct I { int x, y; };
struct M { struct I i; int o __attribute__((deprecated)); int p; };
struct N { int q[2]; struct M m; char s[4]; int z __attribute__((deprecated)); };
union U { int a __attribute__((deprecated)); int b; };
struct V { union U u; int w __attribute__((deprecated)); };
struct I gi;
struct M gm = { 1, 2, 3, 4 };
struct N gn = { 1, 2,
  3, 4, 5, 6,
  "ab",
  7 };
struct N ge[2] = { { 1, 2, 3, 4, 5, 6, "ab", 7 },
  { { 1, 2 }, { { 3 }, 4 },
    { 'a' }, 8 } };
struct M gt[2] = { 1, 2, 3, 4, 5, 6,
  7, 8 };
struct V gv = { 1, 2 };
int f(struct M m, struct M *k);
int main(void) {
  struct M m = { 1, 2, 3, 4 }; struct M n = { {1, 2}, 3, 4 };
  struct M p = { gi, 3 };
  struct M q = { .i.x = 1, 2, 3, 4 };
  int r = f((struct M){ 1, 2,
      3 }, &(struct M){ { 1 },
      3 });
  struct M a = { 1 },
    b = { 1, 2,
      3 }, c = { { 1 },
      4 };
  static struct M st = { 1, 2,
    3 };
  return m.p + n.p + p.p + q.p + r + a.p + b.p + c.p + st.p;
}
