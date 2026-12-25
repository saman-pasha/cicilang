struct F { int a; };
template <class T> struct V {
  T d;
  friend bool operator==(const V &a, const V &b) { return a.d == b.d; }
  friend int neg(const V &a) { return -a.d; }
};
int use(const V<F> &x) {
  int k = 2;
  return neg(x) + k;
}
int main() {
  V<int> i{3};
  return neg(i);
}
