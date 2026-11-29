int main() {
  typedef int *IP;
  auto f = [](IP p) { return p ? 0 : 1; };
  return f(2.5);
}
