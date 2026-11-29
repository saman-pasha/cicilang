int main() {
  int x = 1; long y = 2; int *p = &x; long *q = &y;
  p -= q;
  return 0;
}
