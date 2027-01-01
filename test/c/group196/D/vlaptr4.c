#include <stdio.h>
int main(void) { int b[24]; for (int i = 0; i < 24; i++) b[i] = i; int n = 3; void *v = b;
  printf("%d %d\n", ((int (*)[n]) b)[2][1], ((int (*)[n + 1]) v)[2][1]);
  int x = ((int (*)[n++]) b)[1][0]; printf("%d %d\n", x, n);
  int (*p)[n] = (int (*)[n]) b, (*q)[n] = p + 3; n = 7; printf("%d %d %d\n", (int) (q - p), (int) sizeof(*p), (int) (((int (*)[2]) q) - ((int (*)[2]) p)));
  printf("%d\n", (int) (((int (*)[n]) (b + 14)) - (int (*)[n]) b)); printf("%d\n", (int) sizeof(*(int (*)[n++]) b)); printf("%d\n", n);
  typedef int R[n]; printf("%d %d\n", (*(R *) (b + 8))[1], (int) ((R *) (b + 16) - (R *) b)); }
