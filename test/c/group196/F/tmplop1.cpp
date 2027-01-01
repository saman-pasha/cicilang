// operator templates declared over a class template before it is defined, over an array and over a dependent pointer (1.6.214)
extern "C" int printf(const char *, ...);
template <unsigned N> class Bits; template <unsigned N> Bits<N> operator&(const Bits<N> &a, const Bits<N> &b); template <class T> struct Lst; template <class T> int operator+(const Lst<T> &a, int n);
template <unsigned N> class Bits { static constexpr unsigned W = (N + 63) / 64; unsigned long w_[W] = {}; public: int x = N; Bits() = default; explicit Bits(unsigned long v) : w_{v} {} unsigned long g() const { return w_[0]; } friend Bits operator& <>(const Bits &a, const Bits &b); };
template <unsigned N> Bits<N> operator&(const Bits<N> &a, const Bits<N> &b) { Bits<N> r; for (unsigned i = 0; i < Bits<N>::W; ++i) r.w_[i] = a.w_[i] & b.w_[i]; return r; }
template <class T> struct Lst { int k = sizeof(T); }; template <class T> int operator+(const Lst<T> &a, int n) { return a.k + n; }
struct K { int v; }; template <class T> int operator*(T *p, K k) { return *p * k.v; } template <unsigned N> int operator/(int (&a)[N], K k) { return N + k.v; } template <class T> T operator%(T *p, T n); template <unsigned N> int operator^(int, int (&)[N]);
int main() { Bits<100> a(12), b(10); printf("%lu %d\n", (a & b).g(), a.x); Lst<long> l; printf("%d\n", l + 2); int n = 6, m[4] = {}; printf("%d %d\n", &n * K{7}, m / K{1}); }
