int gv = 1;
int sh(int gv) {
  return gv; }
int en() { int p = 1; auto l = [](int p) { return p; };
  return l(1); }
int cc() { int p = 1; auto l = [&] { int p = 3; return p; }; return l(); }
