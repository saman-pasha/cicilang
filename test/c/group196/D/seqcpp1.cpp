// FLAGS: -Wunsequenced
int f(int, int);
int g(int i, int *a, int n) {
  i = i++;
  i = i++ + 1;
  a[i] = i++;
  a[i++] = i;
  f(i++, i++);
  f(i++, i);
  int k = i++ + i;
  int m = (i = 1) + i;
  i += i++;
  int s = i << i++;
  int t = (i++, i);
  i = ++i;
  i = (i = 2) + 1;
  return k + m + s + t;
}
