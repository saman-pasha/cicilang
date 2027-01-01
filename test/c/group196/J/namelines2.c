struct S { int nope4; };
int g(int, int);
int f(struct S *s) {
  int a = 1 +
    nope2 +
    nope3;
  a = g(a,
        nope4) + s->nope4;
  if (a
      && nope5)
    a = nope6
      + nope7;
  return s->nope4;
}
int b = 1
  + nopeb;
int main(void) { return 0; }
