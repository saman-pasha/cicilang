// 1.6.214: ... in the result of a member template, of a function template and of an instance's own constant
constexpr long gcd(long a, long b) { return b ? gcd(b, a % b) : a; }
constexpr long gcd2(long a, long b) { return b == 0 ? a : gcd2(b, a % b); }
constexpr int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
template <long N> struct Ratio { static constexpr long num = N / gcd2(N, 2); };
template <class Per> struct Q { long v; template <class P2> auto conv() const -> Q<Ratio<gcd(P2::num, Per::num)>> { return {v}; } template <class P2> Q<Ratio<gcd2(P2::num, 3)>> conv2() const { return {v + 1}; } };
template <class P2, class Per> auto conv3(Q<Per> q) -> Q<Ratio<gcd(P2::num, Per::num) + fib(Per::num)>> { return {q.v}; }
template <class T> struct Of; template <long N> struct Of<Q<Ratio<N>>> { static constexpr long n = N; };
int main() { Q<Ratio<12>> s{2}; auto a = s.conv<Ratio<8>>(); auto b = s.conv2<Ratio<18>>(); auto c = conv3<Ratio<8>>(s); static_assert(Of<decltype(a)>::n == 2 && Of<decltype(b)>::n == 3 && Of<decltype(c)>::n == 10); return a.v + b.v + c.v - 7; }
