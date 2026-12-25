// 1.6.214: ... of a body of several statements, and by && and ||
constexpr long g3(long a, long b) { long r = b ? g3(b, a % b) : a; return r; }
constexpr bool even(long n) { bool e = n == 0 || (n > 0 && !even(n - 1)); return e; }
constexpr int fib(int n) { int r = n < 2 ? n : fib(n - 1) + fib(n - 2); return r; }
template <long N> struct Ratio { static constexpr long num = N / g3(N, 2); };
template <class Per> struct Q { long v; template <class P2> auto conv() const -> Q<Ratio<g3(P2::num, Per::num)>> { return {v}; } template <class P2> Q<Ratio<even(P2::num) ? 4 : 6>> conv2() const { return {v + 1}; } };
template <class P2, class Per> auto conv3(Q<Per> q) -> Q<Ratio<g3(P2::num, Per::num) + fib(Per::num)>> { return {q.v}; }
template <class T> struct Of; template <long N> struct Of<Q<Ratio<N>>> { static constexpr long n = N; };
int main() { Q<Ratio<12>> s{2}; auto a = s.conv<Ratio<8>>(); auto b = s.conv2<Ratio<18>>(); auto c = conv3<Ratio<8>>(s); static_assert(Of<decltype(a)>::n == 2 && Of<decltype(b)>::n == 6 && Of<decltype(c)>::n == 10); return a.v + b.v + c.v - 7; }
