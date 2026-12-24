/* a static object named in its own initializer (1.6.214; C17 6.2.1/7) */
int printf(const char *, ...);
int g = sizeof g; char ga[] = { sizeof(g), 2 }; struct T { int a; long b[3]; } gt = { sizeof gt, { sizeof gt.b, sizeof(gt.b[0]) } };
int f(void) { static int sx = sizeof sx; static struct T st = { sizeof st, { sizeof st.b } }; static void *p = &p; static char *q = (char *)&q + 1; enum { E = sizeof(sx) }; static int arr[4] = { sizeof arr / sizeof arr[0], sizeof *arr };
  { static long sx = sizeof(sx); printf("%ld\n", sx); }
  int sy = sizeof sy; static int al = _Alignof(sx) + __alignof__(al); static typeof(sx) sz = sizeof(sz) + 1;
  return sx + st.a + st.b[0] + (p == &p) + (q == (char *)&q + 1) + E + arr[0] + arr[1] + sy + al + sz; }
int main(void) { printf("%d %d %d %ld %ld %d\n", g, ga[0], gt.a, gt.b[0], gt.b[1], f()); return 0; }
