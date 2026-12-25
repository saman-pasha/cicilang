typedef int FT(void);
int n1(void) {
  extern FT m = 0;
  return 1;
}
int n2(void) {
  int (*p)(void) = 0;
  typedef int T = 3;
  return n1();
}
int n3(void) { int n() = 0;
  return n1() + n(); }
FT g3 = 0;
typedef int U = 4;
extern int g5(void) = 1;
int g6(void) = 7,
 g8 = 2;
static int g4(int a) = 0;
