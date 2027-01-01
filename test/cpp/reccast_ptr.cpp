struct S { int a; };
int main() {
  S s{1};
  int *q = (int *) s;
  return q != 0;
}
