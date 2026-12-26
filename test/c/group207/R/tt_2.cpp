template <class T> struct V {
  typename T::type f(typename T::arg);
};
struct N { typedef int type; };
int main() {
  V<N> q;
  return 0; }
