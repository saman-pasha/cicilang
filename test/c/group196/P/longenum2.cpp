// an enumeration of a thousand names in C++ (1.6.196): its enumerators' type its own, a scoped one's names apart, in a class and in a
// namespace
extern "C" int printf(const char *, ...);
#define T(p) p##0, p##1, p##2, p##3, p##4, p##5, p##6, p##7, p##8, p##9
#define H(p) T(p##0), T(p##1), T(p##2), T(p##3), T(p##4), T(p##5), T(p##6), T(p##7), T(p##8), T(p##9)
enum big { H(A0), H(A1), H(A2), H(A3), H(A4), MID = A499 * 2 + 1, H(A5), H(A6), H(A7), H(A8), H(A9), LAST };
enum class sc : unsigned char { H(A0), H(A1), TOP };
namespace n { enum e { H(A0), LAST = A099 + 5 }; int f() { return LAST; } }
struct K { enum { H(M0), MN }; int v[MN]; int g() const { return M099; } };
int f(int) { return 1; }
int f(big) { return 2; }
int f(sc) { return 3; }
int f(n::e) { return 4; }
template <int N> struct V { static const int v = N; };
int main() {
  K k{}; k.v[K::M050] = 9;
  printf("%d %d %d %d\n", MID, A500, A999, LAST);
  printf("%d %d %d %d %d\n", f(LAST), f(sc::TOP), f(n::A050), f(A001 + 0), f(static_cast<big>(3)));
  printf("%d %d %d %d\n", n::f(), k.g(), k.v[50], (int)(sizeof k.v / sizeof k.v[0]));
  printf("%d %d %d\n", V<LAST>::v, V<(int)sc::TOP>::v, V<K::MN>::v);
  return 0;
}
