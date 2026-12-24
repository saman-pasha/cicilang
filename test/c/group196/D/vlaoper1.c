#include <stdio.h>
static int calls; static int n3(void) { calls++; return 3; }
static int (*row(int *b, int k))[4] { calls++; return (int (*)[4]) (b + k); }
int main(void) { int b[24]; for (int i = 0; i < 24; i++) b[i] = i; int n = 3, i = 0; int a[2][n], c[n][n + 1]; int (*p)[n] = (int (*)[n]) b;
  printf("%d\n", (int) sizeof(*p++)); printf("%d\n", (int) (*p)[0]);
  printf("%d\n", (int) sizeof(a[i++])); printf("%d\n", i);
  printf("%d\n", (int) sizeof(c[i++][0])); printf("%d\n", i);
  printf("%d\n", (int) sizeof(p[i++])); printf("%d\n", i);
  printf("%d\n", (int) sizeof(*(p = (int (*)[n]) b))); printf("%d\n", (*p)[1]);
  printf("%d\n", (int) sizeof(*(int (*)[n3()]) b)); printf("%d\n", calls);
  printf("%d\n", (int) sizeof((*(int (*)[n3()]) b)[0])); printf("%d\n", calls);
  printf("%d\n", (int) sizeof(int[n3()])); printf("%d\n", calls);
  printf("%d\n", (int) sizeof(int[n3()][n++])); printf("%d %d\n", calls, n);
  printf("%d\n", (int) sizeof(int (*)[n3()])); printf("%d\n", calls);
  printf("%d\n", (int) sizeof(*row(b, 4))); printf("%d\n", calls);
  __typeof__(int[n++]) q; printf("%d\n", (int) sizeof q); printf("%d\n", n);
  __typeof__(a[i++]) r; printf("%d\n", (int) sizeof r); printf("%d\n", i);
  printf("%d\n", (int) sizeof((*(int (*)[n3()][n++]) b)[1])); printf("%d %d\n", calls, n);
  typedef int R[n++]; printf("%d\n", (int) sizeof(R)); printf("%d\n", n); R z; printf("%d %d\n", (int) sizeof z, n);
  int s = _Alignof(int[n++]); printf("%d %d\n", s, n);
  s = 1 ? sizeof(int[n++]) : 0; printf("%d %d\n", s, n); s = 0 && sizeof(int[n++]); printf("%d %d\n", s, n); }
