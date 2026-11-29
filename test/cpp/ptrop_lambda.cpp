int main() {
  int a = 1; long b = 2;
  auto f = [](int *p, long *q) { return (int)(p - q); };
  return f(&a, &b);
}
