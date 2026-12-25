// the const of an array's typedef is its elements': the same type as `const int[3]', in deduction and in a binding
extern "C" int printf(const char *, ...);
template <class T, class U> struct same { static constexpr bool value = false; };
template <class T> struct same<T, T> { static constexpr bool value = true; };
typedef int A3[3]; typedef const int CA3[3]; using B2 = A3[2];
const A3 ca = {1, 2, 3}; const B2 cb = {{1, 2, 3}, {4, 5, 6}};
struct U { A3 a; const A3 b; int *p; int &r; };
int one = 1;
const U cu{{1, 2, 3}, {1, 2, 3}, &one, one};
static_assert(same<const A3, const int[3]>::value && same<decltype(ca), const int[3]>::value && same<CA3, const int[3]>::value);
static_assert(same<decltype(cu.b), const int[3]>::value && same<decltype((cu.a)), const int (&)[3]>::value && same<const A3 &, const int (&)[3]>::value);
static_assert(same<const B2, const int[2][3]>::value && same<decltype(cb), const int[2][3]>::value && !same<const A3, int[3]>::value);
template <class T> struct K { typedef const T type; };
static_assert(same<K<A3>::type, const int[3]>::value && same<K<int[3]>::type, CA3>::value);
template <class T> int k(const T &t) { return sizeof(T) + t[1]; }
template <class T, unsigned long N> int n(const T (&t)[N]) { return N + t[2]; }
template <class T, unsigned long N> int m(T (&t)[N]) { return N + t[2]; }
template <class T> int which(T &) { return 1; }
template <class T> int which(const T &) { return 2; }
int o(const int (&r)[3]) { return r[0]; }
int h(const A3 &r) { return r[0]; }
int main() {
  A3 b = {4, 5, 6};
  printf("%d %d %d %d %d\n", k(ca), n(ca), m(ca), o(ca), h(ca));
  printf("%d %d %d %d %d\n", k(b), n(b), m(b), o(b), h(b));
  printf("%d %d %d %d\n", which(ca), which(b), which(cu.b), which(cb));
  const auto &[a, c, p, r] = cu;
  static_assert(same<decltype(a), const int[3]>::value && same<decltype(c), const int[3]>::value && same<decltype(p), int *const>::value && same<decltype(r), int &>::value);
  U u2{{1, 2, 3}, {1, 2, 3}, &one, one};
  auto &[a2, c2, p2, r2] = u2;
  static_assert(same<decltype(a2), int[3]>::value && same<decltype(c2), const int[3]>::value && same<decltype(p2), int *>::value);
  const auto [a3, c3, p3, r3] = u2;
  static_assert(same<decltype(a3), const int[3]>::value && same<decltype(p3), int *const>::value);
  int *pp[2] = {&one, b}; const auto [x, y] = pp;
  static_assert(same<decltype(x), int *const>::value);
  r3 = 8; a2[0] = 7;
  printf("%d %d %d %d %d\n", one, u2.a[0], a3[0], *x, y[1] + *p + r);
  for (const A3 &q : cb) printf("%d ", q[2]);
  printf("%zu\n", sizeof cb);
  return 0;
}
