struct S { int a; };
int main() {
  S s{1};
  int *q = reinterpret_cast<int *>(s);
  return q != 0;
}
