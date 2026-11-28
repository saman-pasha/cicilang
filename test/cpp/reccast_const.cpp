struct S { int a; };
int main() {
  S s{1};
  int *q = const_cast<int *>(s);
  return q != 0;
}
