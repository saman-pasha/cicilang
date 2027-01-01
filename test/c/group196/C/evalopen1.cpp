// 1.6.214: a constexpr recursion over values that a template does not know yet is made once they are
extern "C" int printf(const char *, ...);
constexpr long gcd(long a, long b) { return b ? gcd(b, a % b) : a; }
template <long N, long D = 1> struct Ratio { static constexpr long num = N / gcd(N, D), den = D / gcd(N, D); };
template <class R1, class R2> struct Div : Ratio<R1::num * R2::den, R1::den * R2::num> {};
template <bool B, class T = void> struct en { }; template <class T> struct en<true, T> { using type = T; };
template <class Per> struct Q { long v; constexpr explicit Q(long x) : v(x) {}
  template <class P2, class = typename en<Div<P2, Per>::den == 1>::type> constexpr Q(const Q<P2> &o) : v(o.v * Div<P2, Per>::num) {}
  template <class P2> static constexpr bool ok = Div<P2, Per>::den == 1 && gcd(P2::num, Per::num) >= 1;
  template <class P2> auto conv() const -> Q<Ratio<gcd(P2::num, Per::num), gcd(P2::den, Per::den)>> { return Q<Ratio<gcd(P2::num, Per::num), gcd(P2::den, Per::den)>>(v); }
  template <class P2> friend constexpr auto operator+(Q a, Q<P2> b) -> Q<Ratio<gcd(P2::num, Per::num), P2::den * Per::den / gcd(P2::den, Per::den)>> { using R = Ratio<gcd(P2::num, Per::num), P2::den * Per::den / gcd(P2::den, Per::den)>; return R{}.num ? Q<R>(Q<R>(a).v + Q<R>(b).v) : Q<R>(0); }
  template <class P2> int arr(int (*)[gcd(P2::num, Per::num)] = nullptr) { return (int)gcd(v, P2::den); } };
using S = Ratio<1>; using M = Ratio<1, 1000>; using H = Ratio<3600>;
int main() { Q<S> s(2); Q<M> m(5); Q<M> k = s; auto t = s + m; printf("%ld %ld %d %d %ld %d\n", k.v, t.v, Q<S>::ok<H>, Q<H>::ok<S>, s.conv<M>().v, s.arr<M>()); }
