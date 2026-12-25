// a units library: ratios, literal operators, comparison and conversion templates, constexpr tables
extern "C" int printf(const char *, ...);
template <long N, long D = 1> struct Ratio { static constexpr long gcd(long a, long b) { return b ? gcd(b, a % b) : a; } static constexpr long num = N / gcd(N, D), den = D / gcd(N, D); };
template <class R1, class R2> struct Div : Ratio<R1::num * R2::den, R1::den * R2::num> {};
template <class A, class B> constexpr bool same_v = false; template <class A> constexpr bool same_v<A, A> = true;
template <class Rep, class Per> class Quantity;
template <class To, class Rep, class Per> constexpr To qcast(const Quantity<Rep, Per> &q) { using F = Div<Per, typename To::period>; return To(static_cast<typename To::rep>(q.count() * F::num / F::den)); }
template <class Rep, class Per = Ratio<1>> class Quantity { Rep v_{}; public: using rep = Rep; using period = Per; constexpr Quantity() = default; constexpr explicit Quantity(Rep v) : v_(v) {} template <class P2> constexpr Quantity(const Quantity<Rep, P2> &o) requires(Div<P2, Per>::den == 1) : v_(qcast<Quantity>(o).count()) {}
  constexpr Rep count() const { return v_; } constexpr Quantity operator-() const { return Quantity(-v_); } constexpr Quantity &operator+=(Quantity o) { v_ += o.v_; return *this; } friend constexpr Quantity operator+(Quantity a, Quantity b) { return a += b; } friend constexpr bool operator==(Quantity, Quantity) = default; friend constexpr auto operator<=>(Quantity a, Quantity b) { return a.v_ < b.v_ ? -1 : a.v_ > b.v_ ? 1 : 0; } };
using Sec = Quantity<long>; using Milli = Quantity<long, Ratio<1, 1000>>; using Min = Quantity<long, Ratio<60>>;
constexpr Sec operator""_s(unsigned long long v) { return Sec(long(v)); } constexpr Milli operator""_ms(unsigned long long v) { return Milli(long(v)); } constexpr Min operator""_min(unsigned long long v) { return Min(long(v)); }
constexpr Milli table[] = {1_s, 2_min, 3_ms, -4_s}; static_assert(table[1].count() == 120000 && table[0] == 1000_ms);
Milli total(const Milli *p, int n) { Milli t; for (int i = 0; i < n; i++) t += p[i]; return t; }
int main() { Milli a = 5_s + 250_ms; printf("%ld %ld %ld\n", a.count(), qcast<Sec>(a).count(), total(table, 4).count()); printf("%d %d %d\n", 1_min > 59_s, Milli(1_s) < 999_ms, 1_min == 60_s); Sec s = 2_min; s += 1_min; printf("%ld\n", s.count()); using D = Quantity<double>; D d(1.5); printf("%g %g\n", d.count(), qcast<Quantity<double, Ratio<1, 60>>>(d).count()); }
