#define EI(c) __attribute__((enable_if(c, "no")))
template <class T, int N> int arr(T (&a)[N], int i) EI(i < 0 || i >= N) = delete;
template <class T, int N> int arr(T (&a)[N], int i) { return a[i]; }
template <class T> int only(T x) EI(x > 3) { return x; }
int main() { int a[3] = {4, 5, 6};
  only(2);
  only(5);
  return arr(a, 1); }
