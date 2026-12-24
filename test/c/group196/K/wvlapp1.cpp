int f(int n) { int a[n]; a[0] = 1; int b[n][3]; b[0][0] = 2; const int k = 4; int c[k]; c[0] = 1; int m = 5; int d[m + 1]; d[0] = 1; return a[0] + b[0][0] + c[0] + d[0] + (int)sizeof(int[n]); }
void g(int n, int a[n]);
int h(int n) { int (*p)[n] = nullptr; typedef int T[n]; T t; t[0] = 1; return p == nullptr ? t[0] : 0; }
