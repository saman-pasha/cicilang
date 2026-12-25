struct N { N(int) {} };
template <class U> struct H { template <class V> int sz(V u) { return u.none; } int pl() { return 0; } };
int main() {
  H<N> h;
  int a = (int)sizeof(h.sz(N(1)));
  a += h.pl();
  a += h.sz(N(2));
  return a;
}
