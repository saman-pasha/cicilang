struct R { int q; };
struct C { typedef int D; typedef double E; };
template <class T> int f(R r) {
  int k = 0;
  k = (typename T::D)r;
  return k;
}
int g(R r) {
  int a = (typename C::D)r;
  int b = (C::D)r;
  int c = static_cast<typename C::D>(r);
  int d = typename C::D(r);
  double e = (typename C::E)r;
  return a + b;
}
template <class T> int h(T t, R r) { return (typename T::D)r; }
