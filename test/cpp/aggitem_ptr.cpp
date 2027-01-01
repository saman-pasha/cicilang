struct S { int a; int *m; };
int main() {
  long l = 4;
  S s = {1, l};
  return s.a;
}
