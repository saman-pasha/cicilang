/* cicilang 1.6.214: side effects in a sizeof's compound literal, whose brace ends no statement */
int k;
int a = sizeof (int){1};
int f(void) {
  int b = sizeof (int){k++};
  int c = sizeof ((int){k++});
  int d = sizeof (int[]){k++, 2};
  int e = sizeof (k++);
  int g[2] = { sizeof (int){k++}, sizeof(k = 3) };
  return b + c + d + e + g[0] + _Alignof(int);
}
int h(void) { return sizeof (int){k++} + sizeof (struct { int q; }){k--}; }
int h(void) { return sizeof (int){k++}; }
int h1(void) { return sizeof (struct { int q; }){k--}; }
int h2(void) { int x; x = sizeof (int){k++}; return x; }
int h3(void) { int x = 1 + sizeof (int){k++}; return x; }
int h4(void) { int x = 1 + sizeof ((int){k++}); return x; }
