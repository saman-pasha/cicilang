#include <stdio.h>
int main(int argc, char **argv) {
  int a4[2][4] = {{1, 2, 3, 4}, {5, 6, 7, 8}}, n = argc + 3, m[2][n]; m[1][0] = 9;
  extern int un[]; int (*u)[] = &a4[1], (*k)[4] = a4, (*v)[n] = m; const int (*ck)[4] = a4;
  printf("%d %zu\n", (*(argc > 3 ? u : k))[1], sizeof *(argc > 3 ? u : k));
  printf("%d %zu\n", (argc > 3 ? k : v)[1][0], sizeof *(argc > 3 ? k : v));
  printf("%d\n", (argc < 3 ? v : k)[1][0]);
  return 0;
}
