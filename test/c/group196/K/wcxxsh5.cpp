int f(int gv) {
  auto l = [](int gv) { return gv; };
  int k = 1;
  auto m = [k](int k2) { int k = k2; return k; };
  return l(1) + m(2) + nope + gv;
}
