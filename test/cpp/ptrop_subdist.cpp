int main() {
  int a = 1; long b = 2; int *p = &a; long *q = &b;
  return (int)(p - q);
}
