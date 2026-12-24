/* a static bound that names nothing beside those of a parameter and of a local (1.6.209) */
typedef int T;
int f(int n, int *p) {
  int m = 2;
  static int a[p[0]], b[2], c[also];
  static T d[nosuch][3];
  extern int e[(int)sizeof(T) * n];
  static int g[m];
  static int h[m ? nothere : 1];
  return a[0] + b[1];
}
