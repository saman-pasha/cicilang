struct F { int a; };
template <class T> struct V {
  T d;
  bool eq(const V &b) const { return d == b.d; }
  bool lt(const V &b) { return d < b.d; }
};
bool q(const V<F> &a, V<F> &b) { return a.d == b.d; }
template <class T> bool r(const V<T> &a, const T &b) { return a.d == b; }
int main() {
  V<F> v{{1}};
  F f{2};
  return r(v, f);
}
