struct S { long m; };
int main() {
  int x = 1;
  S s{&x};
  return (int)s.m;
}
