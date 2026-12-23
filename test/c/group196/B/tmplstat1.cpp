/* the static data members of a class template: at the definition, and once an instance with what asked it (1.6.196) */
int g(int);
template <class T> struct A {
  static int cnt;
  static int two;
  static const int k = 2.5;
  static constexpr int kc = 3.5;
  static inline int in = 3.5;
  static inline int notused = 6.5;
  static T dep;
  int m() { return in2; }
  static inline int in2 = 7.5;
};
template <class T> int A<T>::cnt = 4.5;
template <class T>
int A<T>::two = 5.5;
template <class T> T A<T>::dep = 6.5;
template <class T> int f(T) { return A<T>::in; }
struct S { static inline int in = 3.5; static const int k = 2.5; static int o; };
int S::o = 4.5;
int main() {
  g(A<int>::cnt);
  g(A<int>::two);
  g(A<char>::two);
  g(A<int>::k + A<int>::kc + A<int>::in);
  g(A<int>::dep);
  A<int> a;
  int arr[A<int>::k];
  const int *p = &A<int>::k;
  return f('c') + f(1) + a.m() + S::in + S::k + S::o + sizeof(arr) + *p;
}
