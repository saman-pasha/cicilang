/* the braced initializer of a class's static data member narrows nothing (1.6.196) */
struct P { char a; int b; };
struct S { static inline signed char arr[2] = { 300, 1 }; static constexpr P p = { 301, 1 };
  static inline int i = { 2.5 };
  static inline long i2 { 3.5 };
  static int k[2]; static inline float f[2][2] = { { 1, 2 }, { 1.5, 0.1 } };
  static inline char a = { 300 }; int m; static const int c = 3; };
int S::k[2] = { 1, 7 };
struct F { static float k[2]; };
float F::k[2] = { 1, 16777217 };
struct B { static const int c = 5; enum { K = 7 }; static inline short a[] = { c, K, sizeof(int), 'x', c + K }; static constexpr double d[] = { 1, 2 };
  static constexpr long l = { c }; static inline const char *n[] = { "a", nullptr }; };
template <class T, int N> struct A { static constexpr T t[] = { N, sizeof(T) }; static T u[2]; static constexpr int k{N}; };
template <class T, int N> T A<T, N>::u[2] = { N, 1 };
constexpr int f(int x) { return x + 1; }
struct D { static constexpr char z[2] = { f(1), f(f(2)) }; static inline unsigned char q = { f(9) }; static inline P ps[] = { 1, 2, { 3, 4 } }; };
int main() { S s; s.m = S::c; return s.m + S::a + S::k[1] + A<char, 3>::t[0] + A<short, 4>::u[1] + A<int, 2>::k + D::z[1] + D::q + B::a[0] + nope; }
