// a constructor template's trailing requires-clause: chosen by it, the instance put out, two told apart, a pack's, a converting one's refusal
extern "C" int printf(const char *, ...);
struct Q { int v; template <class P> Q(P x) requires(sizeof(P) == 4) : v(1) {} template <class P> Q(P x) requires(sizeof(P) == 8) : v(2) {} template <class... Ps> explicit Q(int a, Ps... ps) requires(sizeof...(Ps) == 2) : v(sizeof...(Ps) + a) {} };
template <long N, long D = 1> struct Ratio { static constexpr long gcd(long a, long b) { return b ? gcd(b, a % b) : a; } static constexpr long num = N / gcd(N, D), den = D / gcd(N, D); };
template <class A, class B> struct Div : Ratio<A::num * B::den, A::den * B::num> {};
template <class Per = Ratio<1>> struct T { long v = 0; T() = default; explicit T(long a) : v(a) {} template <class P2> T(const T<P2> &o) requires(Div<P2, Per>::den == 1) : v(o.v * Div<P2, Per>::num) {} };
template <class A, class B> constexpr bool conv = __is_convertible(A, B);
int main() { Q a = 5, b(6), c = 2.5, d(3, 'c', 4L); printf("%d %d %d %d\n", a.v, b.v, c.v, d.v); T<> s(3); T<Ratio<1, 1000>> m = s; T<Ratio<1, 1000>> n(T<Ratio<60>>(2)); printf("%ld %ld\n", m.v, n.v); printf("%d %d %d\n", conv<T<>, T<Ratio<1, 10>>>, conv<T<Ratio<1, 10>>, T<>>, conv<char, Q>); }
