// two lambdas returned by one, each by its place (1.6.214)
int f(int k) {
  auto n1 = [k](int j) {
    if (j) return [] { return 1; };
    return [] { return 2; };
  };
  return 0;
}
