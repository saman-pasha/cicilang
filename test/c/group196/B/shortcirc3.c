int g(char); int h(int); int k; int *p;
int f1(int k) {
  k = 1 || g(300);
  if (1 || g(300)) k = 2;
  while (0 && g(300)) k = 3;
  k = 0 && g(300);
  k = (0 && g(300)) ? 1 : 2;
  k = !(1 || g(300));
  char c = 1 || g(300);
  int a[1 || g(300)];
  a[0 && g(300)] = 1;
  static int s = 1 || 5;
  switch (k) { case 1 || 5: break; }
  k = 1 || k++ + k;
  k = 0 && 1 << 40;
  return 0 && g(300);
}
int s = 0 && 1 << 40;
int s1 = 1 || 300 / 0;
char s2 = 1 || (char)300;
int main(void) { return 0; }
