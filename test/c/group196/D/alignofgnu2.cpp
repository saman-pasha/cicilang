struct S { int a; char c; };
int g(int i, S s) {
  int a = alignof(i);
  a += alignof(s.c);
  a += __alignof__(i);
  a += _Alignof(i);
  a += alignof(int);
  return a;
}
int k = alignof(k);
