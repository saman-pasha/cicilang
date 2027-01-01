int f(const double &d) { return (int) d; } int g(double d) { return (int) d; } int h(const char *const &s) { return s[0]; }
int main() { int i = 0, *p = &i;
#line 40
  int r = f(p);
  r += g(p);
  r += h(i);
  auto l = [](const int &x) { return x; }; r += l(p);
  return r; }
