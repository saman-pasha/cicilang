int g(int);
int f(int n) {
  int k = n ? g(1) : g(2);
  void *p[] = { (void *)&n, (void *)&k };
  [[maybe_unused]] int q = 2;
  return n +;
}
