template <class T> struct V {
  typedef typename T::type t;
};
int main() {
  V<int> q;
  V<int *>::t z;
  return 0; }
