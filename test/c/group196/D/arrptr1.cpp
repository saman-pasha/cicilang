struct C { int z; }; typedef int A3[3]; const int N = 3;
int main() { char s[4]; int m[3]; int n[2][3]; const int (*c1)[3] = &m; int (*c2)[3] = &m; int (*c3)[3] = n; A3 *c4 = &m; int (*c5)[N] = &m; void *v = &m; const void *cv = &s; int *ok = m; int *ok2 = *&m; int *ok3 = n[0]; A3 *c7 = n; auto *c8 = &m; c8 = &n[1]; C cs[2]; C (*c9)[2] = &cs; int (*c10)[1 + 2] = &m;
  int *b1 = &m;
  int (*b2)[3] = m;
  int (*b3)[2] = &m;
  char (*b4)[4] = &m;
  int *b5 = n;
  b1 = &m;
  C *b6 = &cs;
  b1 = n;
  char (*b7)[3] = &m;
  return 0; }
