// a member's value by its class's own typedef (1.6.214)
template <class T> struct V { typedef unsigned long size_type; typedef T value_type; T *b, *e; size_type size() const { return 1; } value_type at(int i) const { return b[i]; } };
int f(const V<long> &v, V<short> &w) {
  int n = v.size(); int m = v.at(1); char c = w.at(2); unsigned k = w.size() + 1;
  return n + m + c + (int)k;
}
