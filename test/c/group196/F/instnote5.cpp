struct R { int q; };
template <class T> int g(T t) {
  int *q = t;
  return 0;
}
template <class T> int k(T t) {
  return g(t);
}
int main() {
  int b = k(1.5);
}
