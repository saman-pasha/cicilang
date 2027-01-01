template <class T> struct B { }; template <class T> struct C { }; template <class T, int N> struct A { };
template <class T> int a(B<T>, T);
template <class T> int b(T (&)[3], T);
template <class T> int c(T (*)(T, int));
template <class T> int d(const T);
template <class T> int e(const T *);
template <class T> int f(T *const *);
template <class T, int N> int g(A<T, N>);
template <class... T> int h(T *...);
template <class T, class... U> int i(T, U...);
template <int N> int j(int);
template <class T = int> int k(int);
template <class T> auto l(T) { return 1; }
template <class T> int m(typename T::x);
int main() {
  int (*p1)(B<int>, long) = a; int (*p2)(C<int>, int) = a;
  int (*p3)(int (&)[3], char) = b; int (*p4)(int (&)[4], int) = b;
  int (*p5)(int (*)(int)) = c; int (*p6)(int (*)(long, int)) = c;
  int (*p7)(const int) = d; int (*p8)(int *) = e; 
  int (*p9)(int **) = f; int (*q1)(A<int, 3>) = g; int (*q2)(B<int>) = g;
  int (*q3)(int *, long) = h; 
  int (*q4)(int *, long) = i; 
  int (*q5)() = i;
  int (*q6)(int) = j; int (*q7)(int) = k; 
  long (*q8)(int) = l; int (*q9)(int) = l; 
  int (*r1)(int) = m;
  int (*r2)(int *) = d; 
  void (*r3)(int) = d; auto x = &d; int y = d;
}
