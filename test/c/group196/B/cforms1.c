/* probes of ordinary C: the default words of forms */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
struct node { struct node *next; int v; };
static int cmp(const void *a, const void *b) { return *(int *)a - *(int *)b; }
int sum(int n, ...) { return n; }
int main(int argc, char **argv) {
  char buf[8]; int arr[4] = {3, 1, 2, 0}; unsigned u = 5; long l = 3; size_t n = sizeof(arr);
  printf("%d %s\n", l, arr[0]);
  printf("%lu\n", n, u);
  printf("%d\n", n);
  strncpy(buf, argv[0], sizeof(argv[0]));
  memset(buf, sizeof(buf), 0);
  if (u < 0) return 1;
  if (argc = 2) puts("x");
  if (argc == 2);
  for (int i = 0; i < 4; i++); arr[0]++;
  qsort(arr, 4, sizeof(int), cmp);
  char *s = malloc(10); if (!s) return 1; s[0] = 'a'; if (s == "abc") puts("eq"); free(s);
  int x = 5; x == 6; u + 1; (void)x;
  switch (argc) { case 1: puts("1"); case 2: puts("2"); }
  arr[5] = 1; int *p = 0; *p = 3; int z = 1 << 40; char c = 200; float f = 0.1; if (f == 0.1) puts("n");
  while (argc--) ; return "a"[0] == 'a' ? 0 : &arr[0] - p;
}
int noret(int a) { if (a) return 1; }
void vr(void) { return 1; }
int uninit(void) { int q; return q; }
struct node mk(void) { struct node t = { .v = 1, .v = 2 }; return t; }
int shadow(int a) { a = a; { int a = 3; (void)a; } return !a == 2 && a & 1 == 1; }
