int o4(long); int p2(int, double); int p3(int, int);
#define T(e) p2(1, e)
int main() { int i = 0; p3(o4(1), o4(1.5f)); p3(1, 2);
  T(i ? 1 : 1.5); T(1.f);
  return 0; }
