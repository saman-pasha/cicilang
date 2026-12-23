#define ID(x) x
#define CMP(a, b) ((a) == (b))
#define TWO 2
#define LT(a, b) ((a) < (b))
unsigned char u; _Bool b;
int g(int i, int j) {
  int r = ID((i < j) == 2);
  r += ID(u == 256);
  r += (i < j) == TWO;
  r += CMP(i < j, 2);
  r += CMP(u, 256);
  r += LT(u, 256);
  r += u == ID(300);
  r += ID(u) == 300;
  r += LT(i, j) == 2;
  r += ID(b) == 2;
  r += ID(!i) == 2;
  return r;
}
