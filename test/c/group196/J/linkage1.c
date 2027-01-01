extern int g1; int g2;
void f(void) {
  extern int q;
  double q;
  int r;
  extern int r;
  extern int s;
  static int s;
  static int t;
  extern int t;
  extern int u;
  extern int u;
  extern int g2;
  { extern int r; int q; int s; }
  extern int v = 3;
  double v;
  extern int h(void);
}
int main(void) { return 0; }
