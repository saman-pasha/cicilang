// a class template's static data members that are pointers, pointers to functions and arrays, each its own object (1.6.214)
#include <cstdio>
template <class T> struct B { static T *w; static T arr[3]; static T *const fixed; static inline T *in = nullptr; static inline T (*fp)(T) = nullptr; static const T *pc; };
template <class T> T *B<T>::w = 0;
template <class T> T B<T>::arr[3] = { 1, 2, 3 };
template <class T> T *const B<T>::fixed = 0;
template <class T> const T *B<T>::pc = nullptr;
int x = 5;
int twice(int k) { return 2 * k; }
struct P { static inline int *w = nullptr; static inline int arr[2] = { 7, 8 }; static inline int (*fp)(int) = nullptr; };
int main() {
  B<int>::w = &x;
  B<int>::arr[1] = 20;
  B<int>::in = &x;
  B<int>::fp = twice;
  B<int>::pc = &x;
  P::w = &x; P::arr[1] = 9; P::fp = twice;
  int *k = B<int>::w;
  printf("%d %d %d %d %d\n", *B<int>::w, B<int>::arr[1], *k, B<int>::fixed == nullptr, *B<int>::in);
  printf("%d %d %d %d %d\n", B<int>::fp(4), *B<int>::pc, *P::w, P::arr[1], P::fp(5));
  if (B<int>::w) puts("set");
  if (B<int>::w == nullptr) puts("null");
  return 0;
}
