struct S {
  int m __attribute__((deprecated("use k")));
  int k;
  [[deprecated("old")]] int f() { return 1; }
  [[deprecated]] static int g() { return 1; }
  static int s [[deprecated]];
};
int main() {
  S s{1, 2};
  S *p = &s;
  int r = s.m;
  r += p->m;
  r += s.f();
  r += S::g();
  r += S::s;
  return r;
}
int S::s = 0;
