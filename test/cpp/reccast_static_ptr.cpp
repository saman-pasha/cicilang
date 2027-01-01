struct S { int a; };
int main() {
  S s{1};
  int *q = static_cast<int *>(s);
  return q != 0;
}
