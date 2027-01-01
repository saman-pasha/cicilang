struct N { N(int) {} };
template <class U> int fi(U u) { return u.none; }
template <class U> struct H { template <class V> int sz(V u) { return u.none; } int pl() { U x; return 0; } };
int main() {
  H<N> h;
  decltype(fi(N(1))) b = 4;
  bool c = noexcept(fi(N(1)));
  if (c)
    b = fi(N(1));
  return b;
}
