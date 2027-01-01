int g(int, int);
int f(int i, int j, int *p) {
  int a = (i, 0) + i++;
  a += (j ? i : j, 1) + j++;
  a += (*p, 2) + (*p)++;
  a += (p[0], 2) + p[0]++;
  a = (i, i++);
  a += ((void) i, 0) + i++;
  a += (i, j) + i++;
  a += (j, i) + i++;
  return a; }
int main() { return 0; }
