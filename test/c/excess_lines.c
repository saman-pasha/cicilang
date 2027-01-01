struct P { int x, y; };
struct P p = { 1, 2,
  3 };
union U { int a; float f; } u = { 1,
  2 };
int s = { 7,
  8 };
int g2[2][2] = { 1, 2, 3, 4,
  5 };
int main(void) {
  struct P lp = { 1, 2,
    3 };
  int la[2] = { 1,
    1, 1 };
  char *t[1] = { "a",
    "b" };
  return p.x + lp.x + la[0] + s + g2[0][0] + (t[0] != 0) + u.a;
}
