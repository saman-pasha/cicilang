void f(int p) { const int m = p; int q = 3; const volatile int v = 3;
  int a1[m] = { 1 }; int a2[q] = { 1 }; int a3[v] = { 1 }; int a4[p] = { 1 }; static int a5[q]; }
void f2(int p) {
  const int n = 3; const int q = p;
  enum { A = q };
  int b[q] = { 1 };
  { int n = p; int c[n] = { 1 }; }
  { extern int n; int g[n] = { 1 }; }
  struct S { int x : q; };
  const int *pn = &n; int d[*pn] = { 1 };
}
void g(const int n) { int c[n] = { 1 }; }
int main(void) { return 0; }
