template <class T> int t(T *) { return 2; } template <class T> int t(const T *) { return 3; } template <class T, int N> int t(T (&)[N]) { return 4 + N; }
template <class T> int s(T) { return 1; } template <class T> int s(T *) { return 2; } template <class T, int N> int s(T (&)[N]) { return 4 + N; }
template <class T> int r(T *) { return 2; } template <class T, int N> int r(T (&)[N]) { return 4 + N; }
int main() {
  const int car[2] = { 1, 2 }; int ar[3]; int k = 0;
  k += t(car);
  k += s(car);
  k += r(ar);
  k += r("ab");
  k += r(&k) + s(k) + t(&k);
  return k; }
