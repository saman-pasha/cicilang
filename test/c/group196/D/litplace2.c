void o4(long); void p2(int, double);
#define T(e) p2(1, e)
#define BAD 2.5f
int f(void) { int i = 0; o4(1.5f); p2(1, 2);
  T(i ? 1 : 1.5); T(1.f);
  char c = -1.5f; o4(BAD);
  return 0; }
