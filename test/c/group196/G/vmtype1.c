#include <stdio.h>
#include <string.h>
struct pt { int x, y; };
static int calls;
static int next(void) { return ++calls + 2; }
static void fill(int r, int c, struct pt g[r][c]) { for (int i = 0; i < r; i++) for (int j = 0; j < c; j++) g[i][j] = (struct pt){i, j}; }
int main(int argc, char **argv) {
  int n = argc + 2;
  struct pt grid[2][n];
  fill(2, n, grid);
  struct pt (*row)[n] = grid, *cell = row[1];
  printf("%d %d %d\n", row[1][2].x, row[1][2].y, cell[1].y);
  row += 1; printf("%d %d\n", row[0][0].x, (*row)[2].y);
  row--; printf("%d %d\n", row[0][0].x, (*row)[1].y);
  typedef double vec[n];
  vec v[2] = {}, *pv = v; const vec *cv = v;
  for (int i = 0; i < n; i++) v[1][i] = i + 0.5;
  printf("%g %g %zu %zu\n", pv[1][2], (*(cv + 1))[1], sizeof *pv, sizeof(vec[3]));
  int (*ar[n])[n]; int body[n][n]; memset(body, 0, sizeof body); body[2][1] = 7;
  for (int i = 0; i < n; i++) ar[i] = &body[i];
  printf("%d %zu %zu\n", (*ar[2])[1], sizeof ar, sizeof *ar[0]);
  int (*z)[next()] = 0; printf("%d %zu %zu %d\n", calls, sizeof *z, sizeof *z, calls);
  char (*text)[n + 1] = (char (*)[n + 1]) "abcdefghijkl";
  printf("%c %c\n", text[1][0], text[2][3]);
  int (*q)[n] = body; int k = 0; while (q < body + n) { k += (*q)[1]; q++; } printf("%d\n", k);
  for (int (*it)[n] = body; it != body + n; ++it) (*it)[0] = 1;
  printf("%d %d\n", body[0][0], body[2][0]);
  return 0;
}
