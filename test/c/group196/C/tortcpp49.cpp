// a big integer with operators, a rational over it, user literals, constexpr arithmetic
extern "C" int printf(const char *, ...); using u32 = unsigned; using u64 = unsigned long long;
template <int N> struct Big {
  u32 d[N]{}; int n = 0;
  constexpr Big() = default; constexpr Big(u64 v) { while (v) { d[n++] = u32(v); v >>= 32; } }
  constexpr explicit operator bool() const { return n != 0; }
  constexpr Big &operator*=(u32 k) { u64 c = 0; for (int i = 0; i < n; ++i) { c += u64(d[i]) * k; d[i] = u32(c); c >>= 32; } if (c) d[n++] = u32(c); return *this; }
  constexpr Big &operator+=(const Big &o) { u64 c = 0; int m = n > o.n ? n : o.n; for (int i = 0; i < m || c; ++i) { c += u64(d[i]) + (i < o.n ? o.d[i] : 0); d[i] = u32(c); c >>= 32; if (i >= n) n = i + 1; } return *this; }
  constexpr u32 divmod(u32 k) { u64 r = 0; for (int i = n; i-- > 0;) { r = r << 32 | d[i]; d[i] = u32(r / k); r %= k; } while (n && !d[n - 1]) --n; return u32(r); }
  friend constexpr Big operator*(Big a, u32 k) { return a *= k; } friend constexpr Big operator+(Big a, const Big &b) { return a += b; }
  friend constexpr bool operator==(const Big &a, const Big &b) { if (a.n != b.n) return false; for (int i = 0; i < a.n; ++i) if (a.d[i] != b.d[i]) return false; return true; }
  friend constexpr auto operator<=>(const Big &a, const Big &b) { if (a.n != b.n) return a.n < b.n ? -1 : 1; for (int i = a.n; i-- > 0;) if (a.d[i] != b.d[i]) return a.d[i] < b.d[i] ? -1 : 1; return 0; }
  void print(char end = '\n') const { char buf[N * 10 + 1]; int k = sizeof buf - 1; buf[k] = 0; Big t = *this; do buf[--k] = char('0' + t.divmod(10)); while (t); printf("%s%c", buf + k, end); }
};
template <int N> constexpr Big<N> fact(unsigned n) { Big<N> r = 1; for (unsigned i = 2; i <= n; ++i) r *= i; return r; }
template <int N> constexpr Big<N> fib(int n) { Big<N> a, b = 1; while (n--) { Big<N> t = a + b; a = b; b = t; } return a; }
constexpr Big<4> operator""_big(const char *s) { Big<4> r; for (; *s; ++s) if (*s != '\'') { r *= 10; r += Big<4>(u64(*s - '0')); } return r; }
static_assert(fact<4>(20) == 2432902008176640000_big); static_assert(fact<4>(25) > fact<4>(24)); static_assert(fib<4>(10) == 55_big && !(fib<4>(10) < 55_big));
int main() { fact<8>(50).print(); fib<8>(300).print(); (340'282'366'920'938'463'463'374'607_big).print(';'); Big<4> x = 7; x = x * 6 + 100_big; x.print(); constexpr auto f = fact<4>(30); f.print(); printf("%d %d\n", bool(x), (x <=> 142_big) == 0); }
