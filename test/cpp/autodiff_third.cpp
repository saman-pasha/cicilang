int main() {
  auto c = [](int x) { return x; };
  auto d = [](int y) { return y; }, e = [](int z) { return z; };
  return c(1);
}
