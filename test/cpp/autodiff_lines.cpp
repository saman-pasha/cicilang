int main() {
  auto c = [](int x) { return x; },
       d = [](int y) { return y; };
  return c(1) + d(2);
}
