struct F { int a; };
template <class T> struct V {
  T d;
  friend bool operator==(const V &a, const V &b) { return a.d == b.d; }
  friend int neg(const V &a) { return -a.d; }
};
int main() {
  V<F> v{{1}}, w{{1}};
  V<int> i{3};
  return neg(i) + (v == w);
}
