template <class T> struct V {
  using t = typename T::type;
};
struct N { };
int main() {
  V<N>::t q;
  return 0; }
