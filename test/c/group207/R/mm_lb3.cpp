namespace n {
template <class P, class T> int lb(T a) { return a; }
template <class T> int lower(T a) { return n::lb<int>(a) + n::lb<int>(1); }
template <class K> struct Fm {
  K k;
  int go() { return lower(k); }
  int find() { return lb<K>(*this, k); }
  template <class R, class S> static int lb(S &&s, K &x) { return s.k + x; }
};
}
int main() { n::Fm<int> f{3}; return f.go() - 4 + f.find() - 6; }
