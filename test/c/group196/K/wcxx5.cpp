int f(int p1) {
  auto l = [&](int lp) { return p1; }; return l(1); }
