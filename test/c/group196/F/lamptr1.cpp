void t(int i) {
  int (*p)(int) = [&](int x) { return x; };
  int (*q)(int) = [=](int x) { return x; };
  int (*r)(int) = [i](int x) { return x + i; };
  int (*s)(int) = [&](auto x) { return x; };
  auto a = +[&] { return 1; };
  auto b = +[] { return 1; };
}
