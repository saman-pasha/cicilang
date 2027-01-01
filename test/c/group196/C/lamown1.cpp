extern "C" int printf(const char *, ...);
int main() {
  int n = 2; int k = 1;
  auto a = [n] { return [n]() mutable { return n--; }; }; auto x = a(); x(); printf("%d ", x());
  auto b = [n] { return [=]() mutable { n += 5; return n; }; }; printf("%d ", b()());
  auto c = [n] { return [n = n * 2]() mutable { return ++n; }; }; printf("%d ", c()());
  auto d = [&k, n] { return [&k, n]() mutable { k += n; n = 0; }; }; auto y = d(); y(); y(); printf("%d ", k);
  auto e = [n](auto g) { return [g, n]() mutable { if (n-- <= 0) return 0; return g(); }; }; auto z = e([] { return 9; }); printf("%d %d %d\n", z(), z(), z());
}
