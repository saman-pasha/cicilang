// a block's enumerator that is no constant beside a constexpr call ([dcl.enum]/5)
int g(int a) { return a; }
constexpr int four() { return 4; }
int f1() { enum { t = four(), u = t + g(1) }; return u; }
int f2() { enum { t = four(), u = t + 1, v = u + g(2) }; return v; }
int f3() { enum E { A = four() }; enum { u = A + g(1) }; return u; }
int f4() { enum { t = four(), u = 1 / (t - 4) }; return u; }
int f5() { enum class E { A = four() - g(1) }; return 0; }
int f6() { const int k = 3; constexpr int m = 5; enum { u = four() + k, v = four() * m + u }; return v; }
template <int N> int f7() { enum { u = four() + N, v = u * N }; return v; }
struct S { static const int q = 3; int f8() { enum { u = four() + q, v = sizeof(S) + four() }; return u + v; } };
int f9() { auto l = [](int a) { enum { u = four() + 2 }; return a + u; }; S s; return l(1) + f7<3>() + s.f8(); }
enum class K { A = four() - g(1) };
enum L : int { LA = four() - g(1) };
enum M { MA = four() - g(1) };
struct C1 { int m;
  enum { B = four() + g(1) };
  enum E : int { A = four() }; };
class C2 { enum class F {
    C = four() + g(1) }; int f(); };
struct C3 { enum { P = four(), Q = P + g(1) }; };
int t0 = 9; int f10() { enum { t0 = four(), u = t0 + g(1) }; return u; }
