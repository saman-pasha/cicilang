struct S { int a; };
int main() {
  S s{1};
  int *p = 0;
  p = s;
  (void)p;
  return 0;
}
