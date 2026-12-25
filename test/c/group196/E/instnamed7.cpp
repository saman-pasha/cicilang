template <class T> struct A { static_assert(sizeof(T) == 4, "four"); T t; };
template <class T> struct K { int n; };
template <class T> int h(K<T> *k) {
  T x;
  return 0;
}
template <class T> int h2(K<T> *k) {
  return sizeof(T);
}
template <class T> int h3(K<T> *k, T *t) {
  t++;
  return 1;
}
K<A<short>> *k2; A<char> *a; K<A<char>> *ka; K<A<long>> *kl;
int main() { return ::h(k2) + ::h3(ka, a) + ::h2(kl); }
