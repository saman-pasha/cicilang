template <class T> struct U { typedef typename T::type t; };
template <class T> struct V {
  typedef typename U<T>::t t;
};
struct N { };
int main() {
  V<N>::t q;
  return 0; }
