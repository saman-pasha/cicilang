struct S { int a; };
int main() {
  S s{1};
  int *p = s;
  (void)p;
  return 0;
}
