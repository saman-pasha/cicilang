#include <stdio.h>
static _Thread_local int tl = 1; const __typeof__(char *) gs = "a"; char *const g2 = "b"; int *volatile vp; static int *const *pp;
int main(void) { static _Thread_local int t2 = 2; const __typeof__(char *) l1 = "c"; char *const l2 = "c";
  printf("%d %d\n", _Generic(&tl, int *: 1, default: 0), _Generic(&t2, int *: 1, default: 0));
  printf("%d %d %d %d\n", _Generic(&gs, char **: 1, char *const *: 2, default: 0), _Generic(&g2, char **: 1, default: 0), _Generic(&l1, char **: 1, default: 0), _Generic(&l2, char **: 1, default: 0));
  printf("%d %d\n", _Generic(&vp, int **: 1, int *volatile *: 2, default: 0), _Generic(pp, int **: 1, int *const *: 3, default: 0));
  char **q = &g2; int *r = &tl; (void)q; (void)r;
  return 0; }
