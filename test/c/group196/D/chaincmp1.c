int f(int); int f0(void); int i, j; int *p, *q; double d;
int g(void) {
  int r = 0;
  if (i < j < 3) r++;
  if ((i < j) < 1) r++;
  if (i == j < 3) r++;
  if (i < j == 3) r++;
  r += i <= j > 1.5;
  r += p > q > 0;
  r += i < j < d;
  r += sizeof(i < j < 3);
  for (int a = 0; a < 10 < 3; a++) r++;
  while (i != j
         >= 2)
    i++;
  return i < 3 ? 1 : i < j < i;
}
int k = 1 < 2 < 3;
int a[1 < 2 < 3];
enum { E = 1 < 2 < 3 };
