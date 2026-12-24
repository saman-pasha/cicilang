int main() {
  int n = 2;
  auto a = [n] { return [n] { n--; }; };
  auto b = [n] { return [&n]() mutable { n--; }; };
  auto c = [n] { return [m = n++]() mutable { return 1; }; };
  auto d = [n] { return [=, &n]() mutable { n = 1; }; };
  auto e = [n] { return [&]() mutable { n = 1; }; };
}
