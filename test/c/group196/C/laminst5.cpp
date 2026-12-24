int main() {
  int n = 2;
  auto c = [n](auto k) { n = k; };
  c(3);
}
