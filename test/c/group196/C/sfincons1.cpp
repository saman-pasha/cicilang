// 1.6.214: the constructions of a plain record that a candidate asks, before C++20's parentheses
extern "C" int printf(const char *, ...); template <class T> T &&dv(); struct No {}; struct Al { int k; }; struct Ct { Ct(int); }; struct Ex { explicit Ex(int, int = 0); Ex(const Ex &) = delete; };
#define P(n, ...) template <class T> auto n(int) -> decltype((__VA_ARGS__), 1) { return 1; } template <class T> int n(...) { return 0; }
#define Q(n, ...) template <class T, class = decltype(__VA_ARGS__)> int n(int) { return 1; } template <class T> int n(...) { return 0; }
P(a1, T{1}) P(a2, T(1)) P(a3, new T(1)) P(a4, T(1, 2)) P(a5, T()) P(a6, T(dv<const T &>())) P(a7, T{dv<const T &>()}) Q(b1, T{1}) Q(b2, T(1)) Q(b3, new T(1)) Q(b4, T(1, 2)) Q(b5, T()) Q(b6, T(dv<const T &>())) Q(b7, T{1, 2}) Q(b8, static_cast<T>(1)) Q(b9, dv<T &>() = dv<const T &>())
#define S(n) printf("%s %d%d%d%d\n", #n, n<No>(0), n<Al>(0), n<Ct>(0), n<Ex>(0));
int main() { S(a1) S(a2) S(a3) S(a4) S(a5) S(a6) S(a7) S(b1) S(b2) S(b3) S(b4) S(b5) S(b6) S(b7) S(b8) S(b9) }
