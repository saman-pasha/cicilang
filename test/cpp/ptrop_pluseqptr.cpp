int main() {
  int a = 1; int *p = &a, *q = &a;
  p += q;
  return 0;
}
