#define ID(x) x
#define ID2(x) ID(x)
#define LE300(a) ((a) < 300)
#define EQ(a, b) (a == b)
#define GT(a, b) a > b
unsigned char u; _Bool b; unsigned w;
int g(int i, int j) {
  int r = ID2((i < j) == 2);
  r += LE300(u);
  r += EQ(u, 256);
  r += GT(u, 256);
  r += ID((u) == 256);
  r += ID(u == (256));
  r += ID((u == 256));
  r += ID(1 + (u == 256));
  r += ID(w < 0);
  r += ID((w) < 0);
  r += GT(0, w);
  r += ID(i < j) == 2;
  r += ID(ID(u) == 256);
  r += ID((u) > ID(256));
  return r;
}
