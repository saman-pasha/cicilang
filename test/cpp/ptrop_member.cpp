struct S { int *p; long *q; };
int main() {
  int a = 1; long b = 2; S s{&a, &b};
  return (int)(s.p - s.q);
}
