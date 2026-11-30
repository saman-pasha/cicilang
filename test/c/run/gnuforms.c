/* GNU's C forms beside 1.6.79's (1.6.80): a range designator, __auto_type, local labels in a macro used twice, the choice
   of an expression by a constant, arithmetic over void and function pointers, an integer plus a pointer, a table of the
   differences of labels' addresses, and a label in a dead if's branch */
#include <stdio.h>
int a[10] = { [2 ... 5] = 7, [8] = 1 };
struct pt { int x, y; } pts[4] = { [1 ... 2].y = 5 };
__auto_type g = 7L;
#define TRY3(x) ({ __label__ again; int n = 0; again: n += (x); if (n < 3 * (x)) goto again; n; })
#define PICK(a, b) __builtin_choose_expr(__builtin_types_compatible_p(__typeof__(a), double), (a) > (b) ? (a) : (b), (a) + (b))
static int fn(void) { return 1; }
static int rel(int i) {
  static const int offs[] = { &&foo - &&foo, &&bar - &&foo, &&hack - &&foo };
  goto *(&&foo + offs[i]);
foo: return 10;
bar: return 20;
hack: return 30;
}
static int deadif(void) {
  int r = 0;
  goto in;
  if (r) r = 5; else {
  in:
    r += 2;
  }
  return r;
}
int main(void) {
  int s = 0;
  for (int i = 0; i < 10; i++) s = s * 3 + a[i];
  __auto_type p = &g;
  char buf[16] = "0123456789abcdef";
  void *v = buf + 10;
  v -= 3; v--; v = 2 + v;
  int (*fp)(void) = fn;
  char *q = 1 + buf;
  double d = 2.5;
  printf("%d %d %d %ld\n", s, pts[1].y + pts[2].y + pts[3].y, TRY3(2) + TRY3(5), *p);
  printf("%.1f %d %c %d %ld %d %c\n", PICK(d, 1.0), PICK(3, 4), *(char *)v, (int)(v - (void *)buf), (long)((fp + 3) - fp), (int)sizeof(void), *q);
  printf("%d %d %d %d\n", rel(0), rel(1), rel(2), deadif());
  return 0;
}
