// an object declared again with another type is out of the scope (1.6.214)
int printf(const char *, ...);
int gx = 1;
double gx = 2.0;
extern char *gs;
int gs;
typedef int T;
typedef char *T;
struct s { int a; } so;
struct t { int b; } so;
int f(int n) {
  int x = 1;
  double x = 2.0;
  char *n = "a";
  int k; int *k;
  printf("%s %s %s %s\n", x, gx, gs, n);
  T t = 3; T *q = "s";
  { char *x = "in"; printf("%d", x); int x; printf("%s", x); }
  for (int i = 0; i < 3; i++) { double i = 2; printf("%d", i); }
  return so.a + so.b + *k;
}
int f2(int n, char *p) {
  char *n = "a";
  printf("%d %d\n", n, p);
  { int p = 3; printf("%d %s\n", p, p); }
  int p = 4;
  printf("%d %s\n", p, n);
  return n;
}
int ga[3];
char ga[4];
int gb[2];
int gb[] = { 1, 2 };
int gb[3];
void h(void) { ga[0] = "a"; gb[0] = 1; }
void j(void) { static int z;
 static double z = 2;
 z %= 3;
 extern int gx;
 extern char *gx;
 gx = "a"; }
