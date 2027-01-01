#include <stdio.h>
int main(int argc, char **argv) {
  int n = argc + 3;
  typedef int row[n];
  n = 9;
  row r, m[2], *pr = m;
  for (int i = 0; i < 4; i++) r[i] = i, m[0][i] = i + 10, m[1][i] = i + 20;
  printf("%zu %zu %zu %zu\n", sizeof(row), sizeof r, sizeof m, sizeof *pr);
  printf("%d %d %d\n", r[3], pr[1][2], m[1][0]);
  int flat[12];
  for (int i = 0; i < 12; i++) flat[i] = i;
  int c = 3;
  int (*v)[c] = (int (*)[c])flat;
  printf("%d %d\n", v[2][1], ((int (*)[c])flat)[3][2]);
  printf("%zu %zu\n", sizeof(int[c]), sizeof(int[c][c + 1]));
  return 0;
}
