int main() {
  int x = 1;
  auto f = [](int a, int *p) { return a + *p; };
  return f(&x, x);
}
