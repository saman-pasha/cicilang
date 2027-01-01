/* the conversions of a constant call's arguments, in a constant expression and in another constant (1.6.196) */
constexpr int f8(signed char c) { return c; }
constexpr int two(signed char a, short b) { return a + b; }
struct S { signed char c; constexpr S(signed char x) : c(x) {} constexpr int m(signed char q) const { return q; } };
constexpr S s(200);
constexpr S s2 = 200;
constexpr S s3{(signed char)1};
static_assert(f8(200) == -56, "x");
int arr[f8(200) + 100];
enum { e = f8(200) };
enum class ec { z = f8(200) };
template <int N> struct T { int n = N; };
T<f8(200)> t;
constexpr int nested = f8(f8(200) + 256);
constexpr int two1 = two(200, 40000);
constexpr int mm = s.m(200);
constexpr int cnd = true ? f8(200) : f8(201);
constexpr int ar[] = {f8(200),
  f8(300)};
constexpr int cexp = f8(100 + 100);
constexpr unsigned char u8 = f8(200);
const int gc = f8(200);
const int gc3 = f8(300);
static const int gc4 = f8(300);
const int gc5 = f8(300) + f8(301);
int main() {
  constexpr int l = f8(200);
  constexpr int l3 = f8(300);
  const int k = f8(200);
  const int k3 = f8(300);
  static const int sk3 = f8(300);
  switch (s.c) {
  case f8(200): return 1;
  }
  if constexpr (f8(200)) return 2;
  int la[f8(200) + 100];
  const int r = k3 + gc3;
  static_assert(f8(200) < 0);
  int run = f8(200) + f8(300);
  return s.c + s2.c + l + k + r + run + l3 + sk3 + sizeof(la);
}
struct Z { static const int zk = f8(200); static constexpr int zc = f8(200); int bf : f8(200) + 57; int dm = f8(300); };
int defarg(int a = f8(300));
template <int N = f8(200)> struct TD {};
